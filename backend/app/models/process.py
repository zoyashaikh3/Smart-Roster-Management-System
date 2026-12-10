from app.extensions import db
from app.models.user import utc_now


class Process(db.Model):
    __tablename__ = 'processes'

    id = db.Column(db.Integer, primary_key=True)
    process_code = db.Column(db.String(40), unique=True, nullable=False, index=True)
    name = db.Column(db.String(120), unique=True, nullable=False, index=True)
    description = db.Column(db.Text, nullable=True)
    incompatible_group = db.Column(db.String(60), nullable=True)
    status = db.Column(db.String(20), nullable=False, default='active', index=True)
    created_at = db.Column(db.DateTime(timezone=True), default=utc_now, nullable=False)
    updated_at = db.Column(db.DateTime(timezone=True), default=utc_now, onupdate=utc_now, nullable=False)

    brand_processes = db.relationship('BrandProcess', back_populates='process', cascade='all, delete-orphan')

    def to_dict(self):
        return {
            'id': self.id,
            'process_code': self.process_code,
            'name': self.name,
            'description': self.description,
            'incompatible_group': self.incompatible_group,
            'status': self.status,
            'brand_count': len([bp for bp in self.brand_processes if bp.status == 'active']),
            'created_at': self.created_at.isoformat() if self.created_at else None,
            'updated_at': self.updated_at.isoformat() if self.updated_at else None,
        }


class BrandProcess(db.Model):
    __tablename__ = 'brand_processes'
    __table_args__ = (
        db.UniqueConstraint('brand_id', 'process_id', name='uq_brand_process'),
    )

    id = db.Column(db.Integer, primary_key=True)
    brand_id = db.Column(db.Integer, db.ForeignKey('brands.id', ondelete='CASCADE'), nullable=False, index=True)
    process_id = db.Column(db.Integer, db.ForeignKey('processes.id', ondelete='CASCADE'), nullable=False, index=True)
    status = db.Column(db.String(20), nullable=False, default='active', index=True)
    created_at = db.Column(db.DateTime(timezone=True), default=utc_now, nullable=False)
    updated_at = db.Column(db.DateTime(timezone=True), default=utc_now, onupdate=utc_now, nullable=False)

    brand = db.relationship('Brand', back_populates='brand_processes', lazy='joined')
    process = db.relationship('Process', back_populates='brand_processes', lazy='joined')
    assignments = db.relationship('EmployeeAssignment', back_populates='brand_process', cascade='all, delete-orphan')
    operating_rules = db.relationship('OperatingRule', back_populates='brand_process', cascade='all, delete-orphan')

    def to_dict(self):
        return {
            'id': self.id,
            'brand_id': self.brand_id,
            'brand_name': self.brand.name if self.brand else None,
            'brand_code': self.brand.brand_code if self.brand else None,
            'process_id': self.process_id,
            'process_name': self.process.name if self.process else None,
            'process_code': self.process.process_code if self.process else None,
            'incompatible_group': self.process.incompatible_group if self.process else None,
            'status': self.status,
            'active_assignments': len([a for a in self.assignments if a.status == 'active']),
            'created_at': self.created_at.isoformat() if self.created_at else None,
        }
