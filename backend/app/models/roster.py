from app.extensions import db
from app.models.user import utc_now


class Roster(db.Model):
    __tablename__ = 'rosters'

    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(150), nullable=False)
    month = db.Column(db.Integer, nullable=False, index=True)
    year = db.Column(db.Integer, nullable=False, index=True)
    scope = db.Column(db.String(30), nullable=False, default='company')  # company, pod, brand
    scope_id = db.Column(db.Integer, nullable=True)
    version = db.Column(db.Integer, nullable=False, default=1)
    parent_roster_id = db.Column(db.Integer, db.ForeignKey('rosters.id', ondelete='SET NULL'), nullable=True)
    status = db.Column(db.String(30), nullable=False, default='Draft', index=True)  # Draft, Validated, Published, Archived
    generated_by = db.Column(db.String(120), nullable=True)
    validated_at = db.Column(db.DateTime(timezone=True), nullable=True)
    published_at = db.Column(db.DateTime(timezone=True), nullable=True)
    notes = db.Column(db.Text, nullable=True)
    created_at = db.Column(db.DateTime(timezone=True), default=utc_now, nullable=False)
    updated_at = db.Column(db.DateTime(timezone=True), default=utc_now, onupdate=utc_now, nullable=False)

    entries = db.relationship('RosterEntry', back_populates='roster', cascade='all, delete-orphan', lazy='select')
    conflicts = db.relationship('RosterConflict', back_populates='roster', cascade='all, delete-orphan', lazy='select')
    change_history = db.relationship(
        'RosterChangeHistory', back_populates='roster', cascade='all, delete-orphan', lazy='select'
    )

    def to_dict(self, include_summary=True):
        data = {
            'id': self.id,
            'name': self.name,
            'month': self.month,
            'year': self.year,
            'scope': self.scope,
            'scope_id': self.scope_id,
            'version': self.version,
            'parent_roster_id': self.parent_roster_id,
            'status': self.status,
            'generated_by': self.generated_by,
            'validated_at': self.validated_at.isoformat() if self.validated_at else None,
            'published_at': self.published_at.isoformat() if self.published_at else None,
            'notes': self.notes,
            'created_at': self.created_at.isoformat() if self.created_at else None,
            'updated_at': self.updated_at.isoformat() if self.updated_at else None,
        }
        if include_summary:
            open_hard = sum(
                1 for c in self.conflicts if c.severity == 'hard' and c.resolution_status == 'Open'
            )
            open_soft = sum(
                1 for c in self.conflicts if c.severity == 'soft' and c.resolution_status == 'Open'
            )
            working_count = sum(1 for e in self.entries if e.status == 'Working')
            weekly_off_count = sum(1 for e in self.entries if e.status == 'Weekly Off')
            leave_count = sum(1 for e in self.entries if e.status == 'Leave')
            comp_off_count = sum(1 for e in self.entries if e.status == 'Comp-Off')
            holiday_count = sum(1 for e in self.entries if e.status == 'Public Holiday')
            data['summary'] = {
                'total_entries': len(self.entries),
                'working': working_count,
                'weekly_off': weekly_off_count,
                'leave': leave_count,
                'comp_off': comp_off_count,
                'public_holiday': holiday_count,
                'hard_conflicts': open_hard,
                'soft_conflicts': open_soft,
                'total_open_conflicts': open_hard + open_soft,
            }
        return data


class RosterEntry(db.Model):
    __tablename__ = 'roster_entries'
    __table_args__ = (
        db.UniqueConstraint('roster_id', 'employee_id', 'roster_date', name='uq_roster_employee_date'),
        db.Index('ix_roster_entries_roster_id_date', 'roster_id', 'roster_date'),
    )

    id = db.Column(db.Integer, primary_key=True)
    roster_id = db.Column(db.Integer, db.ForeignKey('rosters.id', ondelete='CASCADE'), nullable=False, index=True)
    employee_id = db.Column(db.Integer, db.ForeignKey('employees.id', ondelete='CASCADE'), nullable=False, index=True)
    roster_date = db.Column(db.Date, nullable=False, index=True)
    status = db.Column(
        db.String(40), nullable=False, default='Working', index=True
    )  # Working, Weekly Off, Leave, Comp-Off, Public Holiday, Unavailable, Unassigned
    shift_name = db.Column(db.String(60), nullable=False, default='Standard Shift')
    total_workload = db.Column(db.Integer, nullable=False, default=0)
    notes = db.Column(db.Text, nullable=True)
    is_manually_edited = db.Column(db.Boolean, nullable=False, default=False)
    created_at = db.Column(db.DateTime(timezone=True), default=utc_now, nullable=False)
    updated_at = db.Column(db.DateTime(timezone=True), default=utc_now, onupdate=utc_now, nullable=False)

    roster = db.relationship('Roster', back_populates='entries')
    employee = db.relationship('Employee', back_populates='roster_entries', lazy='joined')
    process_assignments = db.relationship(
        'RosterEntryAssignment', back_populates='roster_entry', cascade='all, delete-orphan', lazy='joined'
    )

    def to_dict(self):
        return {
            'id': self.id,
            'roster_id': self.roster_id,
            'employee_id': self.employee_id,
            'employee_code': self.employee.employee_code if self.employee else None,
            'employee_name': self.employee.name if self.employee else None,
            'pod_id': self.employee.pod_id if self.employee else None,
            'pod_name': self.employee.pod.name if self.employee and self.employee.pod else None,
            'roster_date': self.roster_date.isoformat() if self.roster_date else None,
            'status': self.status,
            'shift_name': self.shift_name,
            'total_workload': self.total_workload,
            'notes': self.notes,
            'is_manually_edited': self.is_manually_edited,
            'assignments': [a.to_dict() for a in self.process_assignments],
            'updated_at': self.updated_at.isoformat() if self.updated_at else None,
        }


class RosterEntryAssignment(db.Model):
    __tablename__ = 'roster_entry_assignments'
    __table_args__ = (
        db.UniqueConstraint('roster_entry_id', 'brand_process_id', name='uq_entry_brand_process'),
    )

    id = db.Column(db.Integer, primary_key=True)
    roster_entry_id = db.Column(
        db.Integer, db.ForeignKey('roster_entries.id', ondelete='CASCADE'), nullable=False, index=True
    )
    brand_process_id = db.Column(
        db.Integer, db.ForeignKey('brand_processes.id', ondelete='CASCADE'), nullable=False, index=True
    )
    employee_assignment_id = db.Column(
        db.Integer, db.ForeignKey('employee_assignments.id', ondelete='SET NULL'), nullable=True
    )
    allocated_workload = db.Column(db.Integer, nullable=False, default=0)
    is_backup = db.Column(db.Boolean, nullable=False, default=False)
    created_at = db.Column(db.DateTime(timezone=True), default=utc_now, nullable=False)
    updated_at = db.Column(db.DateTime(timezone=True), default=utc_now, onupdate=utc_now, nullable=False)

    roster_entry = db.relationship('RosterEntry', back_populates='process_assignments')
    brand_process = db.relationship('BrandProcess', lazy='joined')

    def to_dict(self):
        return {
            'id': self.id,
            'roster_entry_id': self.roster_entry_id,
            'brand_process_id': self.brand_process_id,
            'brand_id': self.brand_process.brand_id if self.brand_process else None,
            'brand_name': self.brand_process.brand.name if self.brand_process and self.brand_process.brand else None,
            'process_id': self.brand_process.process_id if self.brand_process else None,
            'process_name': (
                self.brand_process.process.name if self.brand_process and self.brand_process.process else None
            ),
            'employee_assignment_id': self.employee_assignment_id,
            'allocated_workload': self.allocated_workload,
            'is_backup': self.is_backup,
        }
