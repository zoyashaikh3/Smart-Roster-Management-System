from app.extensions import db
from app.models.user import utc_now


class Brand(db.Model):
    __tablename__ = 'brands'

    id = db.Column(db.Integer, primary_key=True)
    brand_code = db.Column(db.String(40), unique=True, nullable=False, index=True)
    name = db.Column(db.String(120), unique=True, nullable=False, index=True)
    description = db.Column(db.Text, nullable=True)
    status = db.Column(db.String(20), nullable=False, default='active', index=True)
    created_at = db.Column(db.DateTime(timezone=True), default=utc_now, nullable=False)
    updated_at = db.Column(db.DateTime(timezone=True), default=utc_now, onupdate=utc_now, nullable=False)

    brand_processes = db.relationship('BrandProcess', back_populates='brand', cascade='all, delete-orphan')

    def to_dict(self, include_processes=False):
        active_bps = [bp for bp in self.brand_processes if bp.status == 'active']
        data = {
            'id': self.id,
            'brand_code': self.brand_code,
            'name': self.name,
            'description': self.description,
            'status': self.status,
            'process_count': len(active_bps),
            'created_at': self.created_at.isoformat() if self.created_at else None,
            'updated_at': self.updated_at.isoformat() if self.updated_at else None,
        }
        if include_processes:
            data['processes'] = [bp.to_dict() for bp in self.brand_processes]
        return data
