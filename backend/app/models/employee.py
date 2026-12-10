from app.extensions import db
from app.models.user import utc_now


class Employee(db.Model):
    __tablename__ = 'employees'

    id = db.Column(db.Integer, primary_key=True)
    employee_code = db.Column(db.String(40), unique=True, nullable=False, index=True)
    name = db.Column(db.String(120), nullable=False, index=True)
    email = db.Column(db.String(150), unique=True, nullable=False, index=True)
    contact_number = db.Column(db.String(30), nullable=True)
    designation = db.Column(db.String(100), nullable=False)
    pod_id = db.Column(db.Integer, db.ForeignKey('pods.id', ondelete='SET NULL'), nullable=True, index=True)
    joining_date = db.Column(db.Date, nullable=False)
    last_working_date = db.Column(db.Date, nullable=True)
    employment_status = db.Column(db.String(20), nullable=False, default='active', index=True)
    default_max_workload = db.Column(db.Integer, nullable=False, default=100)
    created_at = db.Column(db.DateTime(timezone=True), default=utc_now, nullable=False)
    updated_at = db.Column(db.DateTime(timezone=True), default=utc_now, onupdate=utc_now, nullable=False)

    pod = db.relationship('Pod', back_populates='employees', foreign_keys=[pod_id], lazy='joined')
    assignments = db.relationship('EmployeeAssignment', back_populates='employee', cascade='all, delete-orphan')
    weekly_offs = db.relationship('EmployeeWeeklyOff', back_populates='employee', cascade='all, delete-orphan')
    leaves = db.relationship('EmployeeLeave', back_populates='employee', cascade='all, delete-orphan')
    comp_offs = db.relationship('EmployeeCompOff', back_populates='employee', cascade='all, delete-orphan')
    availability_overrides = db.relationship(
        'EmployeeAvailability', back_populates='employee', cascade='all, delete-orphan'
    )
    roster_entries = db.relationship('RosterEntry', back_populates='employee')

    def to_dict(self, include_details=False):
        active_assignments = [a for a in self.assignments if a.status == 'active']
        total_allocated = sum(a.allocated_workload for a in active_assignments)
        data = {
            'id': self.id,
            'employee_code': self.employee_code,
            'name': self.name,
            'email': self.email,
            'contact_number': self.contact_number,
            'designation': self.designation,
            'pod_id': self.pod_id,
            'pod_name': self.pod.name if self.pod else None,
            'joining_date': self.joining_date.isoformat() if self.joining_date else None,
            'last_working_date': self.last_working_date.isoformat() if self.last_working_date else None,
            'employment_status': self.employment_status,
            'default_max_workload': self.default_max_workload,
            'allocated_workload': total_allocated,
            'active_assignment_count': len(active_assignments),
            'created_at': self.created_at.isoformat() if self.created_at else None,
            'updated_at': self.updated_at.isoformat() if self.updated_at else None,
        }
        if include_details:
            data['assignments'] = [a.to_dict() for a in self.assignments]
            data['weekly_offs'] = [w.to_dict() for w in self.weekly_offs]
            data['leaves'] = [l.to_dict() for l in self.leaves]
            data['comp_offs'] = [c.to_dict() for c in self.comp_offs]
        return data
