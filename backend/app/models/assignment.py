from app.extensions import db
from app.models.user import utc_now


class EmployeeAssignment(db.Model):
    __tablename__ = 'employee_assignments'
    __table_args__ = (
        db.UniqueConstraint(
            'employee_id', 'brand_process_id', 'effective_start_date',
            name='uq_emp_brand_process_start'
        ),
    )

    id = db.Column(db.Integer, primary_key=True)
    employee_id = db.Column(db.Integer, db.ForeignKey('employees.id', ondelete='CASCADE'), nullable=False, index=True)
    brand_process_id = db.Column(
        db.Integer, db.ForeignKey('brand_processes.id', ondelete='CASCADE'), nullable=False, index=True
    )
    effective_start_date = db.Column(db.Date, nullable=False, index=True)
    effective_end_date = db.Column(db.Date, nullable=True, index=True)
    status = db.Column(db.String(20), nullable=False, default='active', index=True)
    allocated_workload = db.Column(db.Integer, nullable=False, default=25)
    max_workload = db.Column(db.Integer, nullable=False, default=100)
    is_primary = db.Column(db.Boolean, nullable=False, default=True)
    notes = db.Column(db.String(255), nullable=True)
    created_at = db.Column(db.DateTime(timezone=True), default=utc_now, nullable=False)
    updated_at = db.Column(db.DateTime(timezone=True), default=utc_now, onupdate=utc_now, nullable=False)

    employee = db.relationship('Employee', back_populates='assignments', lazy='joined')
    brand_process = db.relationship('BrandProcess', back_populates='assignments', lazy='joined')

    def to_dict(self):
        return {
            'id': self.id,
            'employee_id': self.employee_id,
            'employee_code': self.employee.employee_code if self.employee else None,
            'employee_name': self.employee.name if self.employee else None,
            'employee_status': self.employee.employment_status if self.employee else None,
            'pod_id': self.employee.pod_id if self.employee else None,
            'pod_name': self.employee.pod.name if self.employee and self.employee.pod else None,
            'brand_process_id': self.brand_process_id,
            'brand_id': self.brand_process.brand_id if self.brand_process else None,
            'brand_name': self.brand_process.brand.name if self.brand_process and self.brand_process.brand else None,
            'process_id': self.brand_process.process_id if self.brand_process else None,
            'process_name': self.brand_process.process.name if self.brand_process and self.brand_process.process else None,
            'effective_start_date': self.effective_start_date.isoformat() if self.effective_start_date else None,
            'effective_end_date': self.effective_end_date.isoformat() if self.effective_end_date else None,
            'status': self.status,
            'allocated_workload': self.allocated_workload,
            'max_workload': self.max_workload,
            'is_primary': self.is_primary,
            'notes': self.notes,
            'created_at': self.created_at.isoformat() if self.created_at else None,
            'updated_at': self.updated_at.isoformat() if self.updated_at else None,
        }


class OperatingRule(db.Model):
    __tablename__ = 'operating_rules'

    id = db.Column(db.Integer, primary_key=True)
    brand_process_id = db.Column(
        db.Integer, db.ForeignKey('brand_processes.id', ondelete='CASCADE'), nullable=False, index=True
    )
    mon = db.Column(db.Boolean, nullable=False, default=True)
    tue = db.Column(db.Boolean, nullable=False, default=True)
    wed = db.Column(db.Boolean, nullable=False, default=True)
    thu = db.Column(db.Boolean, nullable=False, default=True)
    fri = db.Column(db.Boolean, nullable=False, default=True)
    sat = db.Column(db.Boolean, nullable=False, default=True)
    sun = db.Column(db.Boolean, nullable=False, default=False)
    works_on_public_holidays = db.Column(db.Boolean, nullable=False, default=False)
    min_coverage = db.Column(db.Integer, nullable=False, default=1)
    effective_start_date = db.Column(db.Date, nullable=False, index=True)
    effective_end_date = db.Column(db.Date, nullable=True, index=True)
    status = db.Column(db.String(20), nullable=False, default='active', index=True)
    created_at = db.Column(db.DateTime(timezone=True), default=utc_now, nullable=False)
    updated_at = db.Column(db.DateTime(timezone=True), default=utc_now, onupdate=utc_now, nullable=False)

    brand_process = db.relationship('BrandProcess', back_populates='operating_rules', lazy='joined')
    coverage_requirements = db.relationship(
        'CoverageRequirement', back_populates='operating_rule', cascade='all, delete-orphan', lazy='joined'
    )

    def operates_on_weekday(self, weekday: int) -> bool:
        flags = [self.mon, self.tue, self.wed, self.thu, self.fri, self.sat, self.sun]
        return bool(flags[weekday])

    def get_min_coverage_for_weekday(self, weekday: int) -> int:
        for cr in self.coverage_requirements:
            if cr.day_of_week == weekday:
                return cr.min_coverage
        return self.min_coverage

    def to_dict(self):
        return {
            'id': self.id,
            'brand_process_id': self.brand_process_id,
            'brand_id': self.brand_process.brand_id if self.brand_process else None,
            'brand_name': self.brand_process.brand.name if self.brand_process and self.brand_process.brand else None,
            'process_id': self.brand_process.process_id if self.brand_process else None,
            'process_name': self.brand_process.process.name if self.brand_process and self.brand_process.process else None,
            'mon': self.mon,
            'tue': self.tue,
            'wed': self.wed,
            'thu': self.thu,
            'fri': self.fri,
            'sat': self.sat,
            'sun': self.sun,
            'works_on_public_holidays': self.works_on_public_holidays,
            'min_coverage': self.min_coverage,
            'weekday_coverage': {cr.day_of_week: cr.min_coverage for cr in self.coverage_requirements},
            'effective_start_date': self.effective_start_date.isoformat() if self.effective_start_date else None,
            'effective_end_date': self.effective_end_date.isoformat() if self.effective_end_date else None,
            'status': self.status,
            'created_at': self.created_at.isoformat() if self.created_at else None,
            'updated_at': self.updated_at.isoformat() if self.updated_at else None,
        }


class CoverageRequirement(db.Model):
    __tablename__ = 'coverage_requirements'
    __table_args__ = (
        db.UniqueConstraint('operating_rule_id', 'day_of_week', name='uq_operating_rule_weekday'),
    )

    id = db.Column(db.Integer, primary_key=True)
    operating_rule_id = db.Column(
        db.Integer, db.ForeignKey('operating_rules.id', ondelete='CASCADE'), nullable=False, index=True
    )
    day_of_week = db.Column(db.Integer, nullable=False)  # 0=Monday .. 6=Sunday
    min_coverage = db.Column(db.Integer, nullable=False, default=1)
    created_at = db.Column(db.DateTime(timezone=True), default=utc_now, nullable=False)
    updated_at = db.Column(db.DateTime(timezone=True), default=utc_now, onupdate=utc_now, nullable=False)

    operating_rule = db.relationship('OperatingRule', back_populates='coverage_requirements')

    def to_dict(self):
        return {
            'id': self.id,
            'operating_rule_id': self.operating_rule_id,
            'day_of_week': self.day_of_week,
            'min_coverage': self.min_coverage,
        }
