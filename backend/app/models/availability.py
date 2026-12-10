from app.extensions import db
from app.models.user import utc_now

WEEKDAY_NAMES = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday']


class EmployeeWeeklyOff(db.Model):
    __tablename__ = 'employee_weekly_offs'

    id = db.Column(db.Integer, primary_key=True)
    employee_id = db.Column(db.Integer, db.ForeignKey('employees.id', ondelete='CASCADE'), nullable=False, index=True)
    day_of_week = db.Column(db.Integer, nullable=False)  # 0=Mon .. 6=Sun
    effective_start_date = db.Column(db.Date, nullable=False, index=True)
    effective_end_date = db.Column(db.Date, nullable=True, index=True)
    status = db.Column(db.String(20), nullable=False, default='active', index=True)
    created_at = db.Column(db.DateTime(timezone=True), default=utc_now, nullable=False)
    updated_at = db.Column(db.DateTime(timezone=True), default=utc_now, onupdate=utc_now, nullable=False)

    employee = db.relationship('Employee', back_populates='weekly_offs', lazy='joined')

    def to_dict(self):
        return {
            'id': self.id,
            'employee_id': self.employee_id,
            'employee_name': self.employee.name if self.employee else None,
            'employee_code': self.employee.employee_code if self.employee else None,
            'day_of_week': self.day_of_week,
            'day_name': WEEKDAY_NAMES[self.day_of_week] if 0 <= self.day_of_week <= 6 else str(self.day_of_week),
            'effective_start_date': self.effective_start_date.isoformat() if self.effective_start_date else None,
            'effective_end_date': self.effective_end_date.isoformat() if self.effective_end_date else None,
            'status': self.status,
            'created_at': self.created_at.isoformat() if self.created_at else None,
        }


class PublicHoliday(db.Model):
    __tablename__ = 'public_holidays'
    __table_args__ = (
        db.UniqueConstraint('holiday_date', 'name', name='uq_public_holiday_date_name'),
    )

    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(120), nullable=False)
    holiday_date = db.Column(db.Date, nullable=False, index=True)
    description = db.Column(db.Text, nullable=True)
    applicable_calendar = db.Column(db.String(80), nullable=False, default='All')
    status = db.Column(db.String(20), nullable=False, default='active', index=True)
    created_at = db.Column(db.DateTime(timezone=True), default=utc_now, nullable=False)
    updated_at = db.Column(db.DateTime(timezone=True), default=utc_now, onupdate=utc_now, nullable=False)

    def to_dict(self):
        return {
            'id': self.id,
            'name': self.name,
            'holiday_date': self.holiday_date.isoformat() if self.holiday_date else None,
            'description': self.description,
            'applicable_calendar': self.applicable_calendar,
            'status': self.status,
            'created_at': self.created_at.isoformat() if self.created_at else None,
        }


class EmployeeLeave(db.Model):
    __tablename__ = 'employee_leaves'

    id = db.Column(db.Integer, primary_key=True)
    employee_id = db.Column(db.Integer, db.ForeignKey('employees.id', ondelete='CASCADE'), nullable=False, index=True)
    leave_type = db.Column(db.String(60), nullable=False, default='Planned Leave')
    start_date = db.Column(db.Date, nullable=False, index=True)
    end_date = db.Column(db.Date, nullable=False, index=True)
    reason = db.Column(db.Text, nullable=True)
    status = db.Column(db.String(30), nullable=False, default='Pending', index=True)  # Pending, Approved, Rejected
    created_at = db.Column(db.DateTime(timezone=True), default=utc_now, nullable=False)
    updated_at = db.Column(db.DateTime(timezone=True), default=utc_now, onupdate=utc_now, nullable=False)

    employee = db.relationship('Employee', back_populates='leaves', lazy='joined')

    def to_dict(self):
        return {
            'id': self.id,
            'employee_id': self.employee_id,
            'employee_name': self.employee.name if self.employee else None,
            'employee_code': self.employee.employee_code if self.employee else None,
            'pod_name': self.employee.pod.name if self.employee and self.employee.pod else None,
            'leave_type': self.leave_type,
            'start_date': self.start_date.isoformat() if self.start_date else None,
            'end_date': self.end_date.isoformat() if self.end_date else None,
            'reason': self.reason,
            'status': self.status,
            'created_at': self.created_at.isoformat() if self.created_at else None,
            'updated_at': self.updated_at.isoformat() if self.updated_at else None,
        }


class EmployeeCompOff(db.Model):
    __tablename__ = 'employee_comp_offs'

    id = db.Column(db.Integer, primary_key=True)
    employee_id = db.Column(db.Integer, db.ForeignKey('employees.id', ondelete='CASCADE'), nullable=False, index=True)
    comp_off_date = db.Column(db.Date, nullable=False, index=True)
    reason = db.Column(db.Text, nullable=True)
    status = db.Column(db.String(30), nullable=False, default='Pending', index=True)  # Pending, Approved, Rejected
    created_at = db.Column(db.DateTime(timezone=True), default=utc_now, nullable=False)
    updated_at = db.Column(db.DateTime(timezone=True), default=utc_now, onupdate=utc_now, nullable=False)

    employee = db.relationship('Employee', back_populates='comp_offs', lazy='joined')

    def to_dict(self):
        return {
            'id': self.id,
            'employee_id': self.employee_id,
            'employee_name': self.employee.name if self.employee else None,
            'employee_code': self.employee.employee_code if self.employee else None,
            'comp_off_date': self.comp_off_date.isoformat() if self.comp_off_date else None,
            'reason': self.reason,
            'status': self.status,
            'created_at': self.created_at.isoformat() if self.created_at else None,
        }


class EmployeeAvailability(db.Model):
    __tablename__ = 'employee_availability'
    __table_args__ = (
        db.UniqueConstraint('employee_id', 'date', name='uq_employee_availability_date'),
    )

    id = db.Column(db.Integer, primary_key=True)
    employee_id = db.Column(db.Integer, db.ForeignKey('employees.id', ondelete='CASCADE'), nullable=False, index=True)
    date = db.Column(db.Date, nullable=False, index=True)
    is_available = db.Column(db.Boolean, nullable=False, default=False)
    availability_type = db.Column(db.String(40), nullable=False, default='unavailable')
    reason = db.Column(db.Text, nullable=True)
    created_at = db.Column(db.DateTime(timezone=True), default=utc_now, nullable=False)
    updated_at = db.Column(db.DateTime(timezone=True), default=utc_now, onupdate=utc_now, nullable=False)

    employee = db.relationship('Employee', back_populates='availability_overrides', lazy='joined')

    def to_dict(self):
        return {
            'id': self.id,
            'employee_id': self.employee_id,
            'employee_name': self.employee.name if self.employee else None,
            'employee_code': self.employee.employee_code if self.employee else None,
            'date': self.date.isoformat() if self.date else None,
            'is_available': self.is_available,
            'availability_type': self.availability_type,
            'reason': self.reason,
            'created_at': self.created_at.isoformat() if self.created_at else None,
        }
