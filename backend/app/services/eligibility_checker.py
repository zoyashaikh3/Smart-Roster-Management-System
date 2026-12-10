from datetime import date
from app.models.assignment import EmployeeAssignment
from app.models.process import BrandProcess


def get_effective_assignments_for_employee(
    employee_id: int,
    target_date: date,
    assignments: list[EmployeeAssignment],
    allowed_bp_ids: set[int] | None = None,
) -> list[EmployeeAssignment]:
    """Return active EmployeeAssignments for employee_id effective on target_date."""
    result = []
    for a in assignments:
        if a.employee_id != employee_id or a.status != 'active':
            continue
        if allowed_bp_ids is not None and a.brand_process_id not in allowed_bp_ids:
            continue
        if a.effective_start_date > target_date:
            continue
        if a.effective_end_date is not None and a.effective_end_date < target_date:
            continue
        result.append(a)
    return result


def has_incompatible_process_conflict(
    assigned_brand_processes: list[BrandProcess], candidate_bp: BrandProcess
) -> tuple[bool, str | None]:
    """
    Check if candidate_bp conflicts with already assigned processes on the same employee-day.
    Processes sharing a non-null incompatible_group (with different process IDs) are mutually exclusive.
    """
    cand_group = candidate_bp.process.incompatible_group if candidate_bp.process else None
    if not cand_group:
        return False, None

    for existing_bp in assigned_brand_processes:
        if existing_bp.id == candidate_bp.id:
            continue
        existing_group = existing_bp.process.incompatible_group if existing_bp.process else None
        if (
            existing_group
            and existing_group == cand_group
            and existing_bp.process_id != candidate_bp.process_id
        ):
            return (
                True,
                f'Process "{candidate_bp.process.name}" is incompatible with "{existing_bp.process.name}" '
                f'(group: {cand_group}).',
            )
    return False, None
