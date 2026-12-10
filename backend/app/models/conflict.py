from app.extensions import db
from app.models.user import utc_now


class RosterConflict(db.Model):
    __tablename__ = 'roster_conflicts'

    id = db.Column(db.Integer, primary_key=True)
    roster_id = db.Column(db.Integer, db.ForeignKey('rosters.id', ondelete='CASCADE'), nullable=False, index=True)
    conflict_type = db.Column(db.String(80), nullable=False, index=True)
    severity = db.Column(db.String(20), nullable=False, default='hard', index=True)  # hard, soft
    conflict_date = db.Column(db.Date, nullable=True, index=True)
    employee_id = db.Column(db.Integer, db.ForeignKey('employees.id', ondelete='SET NULL'), nullable=True, index=True)
    brand_id = db.Column(db.Integer, db.ForeignKey('brands.id', ondelete='SET NULL'), nullable=True, index=True)
    process_id = db.Column(db.Integer, db.ForeignKey('processes.id', ondelete='SET NULL'), nullable=True, index=True)
    brand_process_id = db.Column(
        db.Integer, db.ForeignKey('brand_processes.id', ondelete='SET NULL'), nullable=True, index=True
    )
    required_coverage = db.Column(db.Integer, nullable=False, default=0)
    actual_coverage = db.Column(db.Integer, nullable=False, default=0)
    missing_coverage = db.Column(db.Integer, nullable=False, default=0)
    explanation = db.Column(db.Text, nullable=False)
    resolution_status = db.Column(db.String(30), nullable=False, default='Open', index=True)  # Open, Resolved, Acknowledged
    resolved_at = db.Column(db.DateTime(timezone=True), nullable=True)
    created_at = db.Column(db.DateTime(timezone=True), default=utc_now, nullable=False)
    updated_at = db.Column(db.DateTime(timezone=True), default=utc_now, onupdate=utc_now, nullable=False)

    roster = db.relationship('Roster', back_populates='conflicts')
    employee = db.relationship('Employee', lazy='joined')
    brand = db.relationship('Brand', lazy='joined')
    process = db.relationship('Process', lazy='joined')

    def to_dict(self):
        return {
            'id': self.id,
            'roster_id': self.roster_id,
            'conflict_type': self.conflict_type,
            'severity': self.severity,
            'date': self.conflict_date.isoformat() if self.conflict_date else None,
            'conflict_date': self.conflict_date.isoformat() if self.conflict_date else None,
            'employee_id': self.employee_id,
            'employee_name': self.employee.name if self.employee else None,
            'employee_code': self.employee.employee_code if self.employee else None,
            'brand_id': self.brand_id,
            'brand_name': self.brand.name if self.brand else None,
            'process_id': self.process_id,
            'process_name': self.process.name if self.process else None,
            'brand_process_id': self.brand_process_id,
            'required_coverage': self.required_coverage,
            'actual_coverage': self.actual_coverage,
            'missing_coverage': self.missing_coverage,
            'explanation': self.explanation,
            'resolution_status': self.resolution_status,
            'resolved_at': self.resolved_at.isoformat() if self.resolved_at else None,
            'created_at': self.created_at.isoformat() if self.created_at else None,
        }


class RosterChangeHistory(db.Model):
    __tablename__ = 'roster_change_history'

    id = db.Column(db.Integer, primary_key=True)
    roster_id = db.Column(db.Integer, db.ForeignKey('rosters.id', ondelete='CASCADE'), nullable=False, index=True)
    roster_entry_id = db.Column(db.Integer, db.ForeignKey('roster_entries.id', ondelete='SET NULL'), nullable=True)
    employee_id = db.Column(db.Integer, db.ForeignKey('employees.id', ondelete='SET NULL'), nullable=True)
    change_type = db.Column(db.String(60), nullable=False)
    changed_field = db.Column(db.String(80), nullable=True)
    previous_value = db.Column(db.Text, nullable=True)
    new_value = db.Column(db.Text, nullable=True)
    reason = db.Column(db.Text, nullable=True)
    changed_by = db.Column(db.String(120), nullable=True)
    created_at = db.Column(db.DateTime(timezone=True), default=utc_now, nullable=False, index=True)

    roster = db.relationship('Roster', back_populates='change_history')
    employee = db.relationship('Employee', lazy='joined')

    def to_dict(self):
        return {
            'id': self.id,
            'roster_id': self.roster_id,
            'roster_entry_id': self.roster_entry_id,
            'employee_id': self.employee_id,
            'employee_name': self.employee.name if self.employee else None,
            'change_type': self.change_type,
            'changed_field': self.changed_field,
            'previous_value': self.previous_value,
            'new_value': self.new_value,
            'reason': self.reason,
            'changed_by': self.changed_by,
            'created_at': self.created_at.isoformat() if self.created_at else None,
        }
