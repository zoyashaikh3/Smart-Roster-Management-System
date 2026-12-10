from app.extensions import db
from app.models.assignment import EmployeeAssignment, OperatingRule
from app.models.availability import (
    EmployeeAvailability,
    EmployeeCompOff,
    EmployeeLeave,
    EmployeeWeeklyOff,
    PublicHoliday,
)
from app.models.conflict import RosterChangeHistory, RosterConflict
from app.models.employee import Employee
from app.models.process import BrandProcess
from app.models.roster import Roster, RosterEntry
from app.models.user import utc_now
from app.services.conflict_detector import detect_roster_conflicts


def validate_roster(roster: Roster, changed_by: str = 'System', record_history: bool = True) -> dict:
    """
    Re-evaluate all constraints for `roster`, replace its open conflicts with fresh detections,
    and update roster status (Draft vs Validated).
    """
    entries = RosterEntry.query.filter_by(roster_id=roster.id).all()
    employees = Employee.query.all()
    brand_processes = BrandProcess.query.all()
    assignments = EmployeeAssignment.query.all()
    operating_rules = OperatingRule.query.filter_by(status='active').all()
    weekly_offs = EmployeeWeeklyOff.query.filter_by(status='active').all()
    public_holidays = PublicHoliday.query.filter_by(status='active').all()
    leaves = EmployeeLeave.query.filter_by(status='Approved').all()
    comp_offs = EmployeeCompOff.query.filter_by(status='Approved').all()
    availability_overrides = EmployeeAvailability.query.all()

    detected = detect_roster_conflicts(
        roster=roster,
        entries=entries,
        employees=employees,
        brand_processes=brand_processes,
        assignments=assignments,
        operating_rules=operating_rules,
        weekly_offs=weekly_offs,
        public_holidays=public_holidays,
        leaves=leaves,
        comp_offs=comp_offs,
        availability_overrides=availability_overrides,
    )

    # Clear existing conflicts for this roster and persist fresh validation output
    RosterConflict.query.filter_by(roster_id=roster.id).delete(synchronize_session=False)

    created_conflicts = []
    for item in detected:
        c = RosterConflict(
            roster_id=roster.id,
            conflict_type=item['conflict_type'],
            severity=item['severity'],
            conflict_date=item['conflict_date'],
            employee_id=item['employee_id'],
            brand_id=item['brand_id'],
            process_id=item['process_id'],
            brand_process_id=item['brand_process_id'],
            required_coverage=item['required_coverage'],
            actual_coverage=item['actual_coverage'],
            missing_coverage=item['missing_coverage'],
            explanation=item['explanation'],
            resolution_status='Open',
        )
        db.session.add(c)
        created_conflicts.append(c)

    hard_count = sum(1 for c in created_conflicts if c.severity == 'hard')
    soft_count = sum(1 for c in created_conflicts if c.severity == 'soft')

    previous_status = roster.status
    if roster.status != 'Published':
        if hard_count == 0:
            roster.status = 'Validated'
            roster.validated_at = utc_now()
        else:
            roster.status = 'Draft'
            roster.validated_at = None

    if record_history:
        db.session.add(
            RosterChangeHistory(
                roster_id=roster.id,
                change_type='validated',
                changed_field='status',
                previous_value=previous_status,
                new_value=roster.status,
                reason=f'Validation completed: {hard_count} hard conflict(s), {soft_count} soft warning(s).',
                changed_by=changed_by,
            )
        )

    db.session.flush()
    return {
        'roster_id': roster.id,
        'status': roster.status,
        'is_valid': hard_count == 0,
        'hard_conflicts': hard_count,
        'soft_conflicts': soft_count,
        'conflicts': [c.to_dict() for c in created_conflicts],
    }
