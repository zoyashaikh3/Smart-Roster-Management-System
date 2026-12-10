from app.extensions import db
from app.models.user import utc_now


class Pod(db.Model):
    __tablename__ = 'pods'

    id = db.Column(db.Integer, primary_key=True)
    pod_code = db.Column(db.String(40), unique=True, nullable=False, index=True)
    name = db.Column(db.String(120), unique=True, nullable=False, index=True)
    description = db.Column(db.Text, nullable=True)
    lead_employee_id = db.Column(
        db.Integer,
        db.ForeignKey('employees.id', use_alter=True, name='fk_pods_lead_employee_id', ondelete='SET NULL'),
        nullable=True,
        index=True,
    )
    status = db.Column(db.String(20), nullable=False, default='active', index=True)
    created_at = db.Column(db.DateTime(timezone=True), default=utc_now, nullable=False)
    updated_at = db.Column(db.DateTime(timezone=True), default=utc_now, onupdate=utc_now, nullable=False)

    employees = db.relationship(
        'Employee',
        back_populates='pod',
        foreign_keys='Employee.pod_id',
        lazy='select',
    )
    lead_employee = db.relationship(
        'Employee',
        foreign_keys=[lead_employee_id],
        post_update=True,
        lazy='joined',
    )

    def to_dict(self, include_employees=False):
        data = {
            'id': self.id,
            'pod_code': self.pod_code,
            'name': self.name,
            'description': self.description,
            'lead_employee_id': self.lead_employee_id,
            'lead_employee_name': self.lead_employee.name if self.lead_employee else None,
            'lead_employee_code': self.lead_employee.employee_code if self.lead_employee else None,
            'status': self.status,
            'employee_count': len([e for e in self.employees if e.employment_status == 'active']),
            'total_employee_count': len(self.employees),
            'created_at': self.created_at.isoformat() if self.created_at else None,
            'updated_at': self.updated_at.isoformat() if self.updated_at else None,
        }
        if include_employees:
            data['employees'] = [e.to_dict() for e in self.employees]
        return data
