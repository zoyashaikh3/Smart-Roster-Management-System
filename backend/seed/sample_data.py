import os
import sys
from datetime import date

# Ensure backend root is on sys.path when executed directly
BACKEND_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
if BACKEND_DIR not in sys.path:
    sys.path.insert(0, BACKEND_DIR)

from app import create_app
from app.extensions import db
from app.models.assignment import CoverageRequirement, EmployeeAssignment, OperatingRule
from app.models.availability import (
    EmployeeAvailability,
    EmployeeCompOff,
    EmployeeLeave,
    EmployeeWeeklyOff,
    PublicHoliday,
)
from app.models.brand import Brand
from app.models.employee import Employee
from app.models.pod import Pod
from app.models.process import BrandProcess, Process
from app.models.roster import Roster
from app.models.user import User
from app.services.roster_generator import generate_monthly_roster


def seed_database(generate_initial_roster: bool = True):
    today = date.today()
    month_start = date(today.year, today.month, 1)
    effective_start = date(2026, 1, 1)

    # 1. Operations Manager Account
    admin_email = os.environ.get('ADMIN_EMAIL', 'admin@datastraw.com').strip().lower()
    admin_password = os.environ.get('ADMIN_PASSWORD', 'Admin@123')
    admin_name = os.environ.get('ADMIN_NAME', 'Operations Manager')

    admin = User.query.filter_by(email=admin_email).first()
    if not admin:
        admin = User(email=admin_email, name=admin_name, role='operations_manager', is_active=True)
        admin.set_password(admin_password)
        db.session.add(admin)
        db.session.flush()

    # 2. Operational Pods (3 Pods)
    pod_specs = [
        ('POD-01', 'Pod Alpha - Core CX', 'Handles primary D2C skincare, coffee, and wellness brands.'),
        ('POD-02', 'Pod Beta - Growth & Retention', 'Handles high-velocity apparel, home, and nutrition brands.'),
        ('POD-03', 'Pod Gamma - Scale & Logistics', 'Handles multi-resource enterprise D2C accounts and NDR operations.'),
    ]
    pods = {}
    for code, name, desc in pod_specs:
        pod = Pod.query.filter_by(pod_code=code).first()
        if not pod:
            pod = Pod(pod_code=code, name=name, description=desc, status='active')
            db.session.add(pod)
            db.session.flush()
        pods[code] = pod

    # 3. Employees (32 active + 2 inactive = 34 total)
    employee_specs = [
        # Pod Alpha (11 active + 1 inactive)
        ('EMP-001', 'Aarav Sharma', 'aarav.sharma@datastraw.com', '+91-9810000001', 'Pod Lead - CX', 'POD-01', 'active', 100),
        ('EMP-002', 'Priya Nair', 'priya.nair@datastraw.com', '+91-9810000002', 'Senior CX Specialist', 'POD-01', 'active', 100),
        ('EMP-003', 'Rohan Verma', 'rohan.verma@datastraw.com', '+91-9810000003', 'CX Executive', 'POD-01', 'active', 100),
        ('EMP-004', 'Ananya Iyer', 'ananya.iyer@datastraw.com', '+91-9810000004', 'CX Executive', 'POD-01', 'active', 100),
        ('EMP-005', 'Kabir Mehta', 'kabir.mehta@datastraw.com', '+91-9810000005', 'Retention Specialist', 'POD-01', 'active', 100),
        ('EMP-006', 'Sneha Kulkarni', 'sneha.kulkarni@datastraw.com', '+91-9810000006', 'CX Executive', 'POD-01', 'active', 100),
        ('EMP-007', 'Vikram Joshi', 'vikram.joshi@datastraw.com', '+91-9810000007', 'NDR Specialist', 'POD-01', 'active', 100),
        ('EMP-008', 'Meera Pillai', 'meera.pillai@datastraw.com', '+91-9810000008', 'CX Executive', 'POD-01', 'active', 100),
        ('EMP-009', 'Arjun Rao', 'arjun.rao@datastraw.com', '+91-9810000009', 'Multi-Brand Specialist', 'POD-01', 'active', 100),
        ('EMP-010', 'Divya Menon', 'divya.menon@datastraw.com', '+91-9810000010', 'ACC Specialist', 'POD-01', 'active', 100),
        ('EMP-011', 'Nikhil Kapoor', 'nikhil.kapoor@datastraw.com', '+91-9810000011', 'VIP Escalation Lead', 'POD-01', 'active', 100),
        ('EMP-033', 'Ritu Saxena', 'ritu.saxena@datastraw.com', '+91-9810000033', 'Former CX Associate', 'POD-01', 'inactive', 100),
        # Pod Beta (10 active + 1 inactive)
        ('EMP-012', 'Siddharth Malhotra', 'siddharth.m@datastraw.com', '+91-9810000012', 'Pod Lead - Growth', 'POD-02', 'active', 100),
        ('EMP-013', 'Kavya Deshmukh', 'kavya.deshmukh@datastraw.com', '+91-9810000013', 'Senior CX Specialist', 'POD-02', 'active', 100),
        ('EMP-014', 'Aditya Bansal', 'aditya.bansal@datastraw.com', '+91-9810000014', 'CX Executive', 'POD-02', 'active', 100),
        ('EMP-015', 'Neha Agarwal', 'neha.agarwal@datastraw.com', '+91-9810000015', 'Retention Specialist', 'POD-02', 'active', 100),
        ('EMP-016', 'Pranav Tiwari', 'pranav.tiwari@datastraw.com', '+91-9810000016', 'ACC Specialist', 'POD-02', 'active', 100),
        ('EMP-017', 'Ishita Roy', 'ishita.roy@datastraw.com', '+91-9810000017', 'CX Executive', 'POD-02', 'active', 100),
        ('EMP-018', 'Karan Bhatia', 'karan.bhatia@datastraw.com', '+91-9810000018', 'NDR Specialist', 'POD-02', 'active', 100),
        ('EMP-019', 'Pooja Hegde', 'pooja.hegde@datastraw.com', '+91-9810000019', 'CX Executive', 'POD-02', 'active', 100),
        ('EMP-020', 'Manish Sinha', 'manish.sinha@datastraw.com', '+91-9810000020', 'Multi-Brand Specialist', 'POD-02', 'active', 100),
        ('EMP-021', 'Tanvi Gokhale', 'tanvi.gokhale@datastraw.com', '+91-9810000021', 'CX Executive', 'POD-02', 'active', 100),
        ('EMP-034', 'Deepak Chawla', 'deepak.chawla@datastraw.com', '+91-9810000034', 'Former NDR Associate', 'POD-02', 'inactive', 100),
        # Pod Gamma (11 active)
        ('EMP-022', 'Devika Krishnan', 'devika.k@datastraw.com', '+91-9810000022', 'Pod Lead - Scale', 'POD-03', 'active', 100),
        ('EMP-023', 'Harsh Vardhan', 'harsh.vardhan@datastraw.com', '+91-9810000023', 'Senior CX Specialist', 'POD-03', 'active', 100),
        ('EMP-024', 'Rhea Dsouza', 'rhea.dsouza@datastraw.com', '+91-9810000024', 'ACC Specialist', 'POD-03', 'active', 100),
        ('EMP-025', 'Gaurav Sethi', 'gaurav.sethi@datastraw.com', '+91-9810000025', 'Retention Specialist', 'POD-03', 'active', 100),
        ('EMP-026', 'Shruti Mishra', 'shruti.mishra@datastraw.com', '+91-9810000026', 'CX Executive', 'POD-03', 'active', 100),
        ('EMP-027', 'Varun Chatterjee', 'varun.c@datastraw.com', '+91-9810000027', 'CX Executive', 'POD-03', 'active', 100),
        ('EMP-028', 'Nandini Bose', 'nandini.bose@datastraw.com', '+91-9810000028', 'CX Executive', 'POD-03', 'active', 100),
        ('EMP-029', 'Yashwant Patil', 'yashwant.patil@datastraw.com', '+91-9810000029', 'NDR Specialist', 'POD-03', 'active', 100),
        ('EMP-030', 'Kritika Sen', 'kritika.sen@datastraw.com', '+91-9810000030', 'CX Executive', 'POD-03', 'active', 100),
        ('EMP-031', 'Tushar Jain', 'tushar.jain@datastraw.com', '+91-9810000031', 'Retention Specialist', 'POD-03', 'active', 100),
        ('EMP-032', 'Alisha Khan', 'alisha.khan@datastraw.com', '+91-9810000032', 'CX Executive', 'POD-03', 'active', 100),
    ]

    employees = {}
    for idx, (code, name, email, phone, desig, pod_code, status, max_wl) in enumerate(employee_specs):
        emp = Employee.query.filter_by(employee_code=code).first()
        if not emp:
            emp = Employee(
                employee_code=code,
                name=name,
                email=email,
                contact_number=phone,
                designation=desig,
                pod_id=pods[pod_code].id,
                joining_date=date(2025, 6, 1) if status == 'active' else date(2025, 1, 15),
                last_working_date=None if status == 'active' else date(2026, 10, 31),
                employment_status=status,
                default_max_workload=max_wl,
            )
            db.session.add(emp)
            db.session.flush()
        employees[code] = emp

    # Assign 3 Pod Leads
    pods['POD-01'].lead_employee_id = employees['EMP-001'].id
    pods['POD-02'].lead_employee_id = employees['EMP-012'].id
    pods['POD-03'].lead_employee_id = employees['EMP-022'].id
    db.session.flush()

    # 4. Processes (4 core + 1 specialized exclusive process for zero-backup demo)
    process_specs = [
        ('PROC-CS', 'Customer Support', 'Omnichannel ticket, chat, and voice customer support.', None),
        ('PROC-ACC', 'Abandoned Cart Conversion', 'Proactive outreach to recover abandoned checkout carts.', None),
        ('PROC-RET', 'Retention', 'Repeat purchase campaigns, subscription saves, and win-back flows.', None),
        ('PROC-NDR', 'NDR Management', 'Non-delivery report resolution and courier reattempt coordination.', None),
        ('PROC-VIP', 'VIP Concierge', 'Dedicated high-value order concierge handled by specialized leads.', None),
    ]
    processes = {}
    for code, name, desc, incomp_group in process_specs:
        proc = Process.query.filter_by(process_code=code).first()
        if not proc:
            proc = Process(
                process_code=code,
                name=name,
                description=desc,
                incompatible_group=incomp_group,
                status='active',
            )
            db.session.add(proc)
            db.session.flush()
        processes[code] = proc

    # 5. Brands (10 D2C brands: 8 single-resource + 2 multi-resource)
    brand_specs = [
        ('BRD-001', 'AuraSkin', 'Clean skincare & botanicals (Single-resource brand).'),
        ('BRD-002', 'VelvetBrew', 'Specialty artisan coffee subscriptions (Single-resource brand).'),
        ('BRD-003', 'PeakStride', 'Performance running footwear (Single-resource brand).'),
        ('BRD-004', 'LumaHome', 'Minimalist smart home lighting (Single-resource brand).'),
        ('BRD-005', 'NourishBite', 'Functional plant-based snacks (Single-resource brand).'),
        ('BRD-006', 'ZenThread', 'Sustainable organic loungewear (Single-resource brand).'),
        ('BRD-007', 'BoltGear', 'Modular travel & tech accessories (Single-resource brand).'),
        ('BRD-008', 'PurePaws', 'Holistic pet nutrition & care (Single-resource brand).'),
        ('BRD-009', 'VerveWear', 'High-volume athleisure D2C brand (Multi-resource brand).'),
        ('BRD-010', 'GlamCraft', 'Flagship beauty & cosmetics marketplace (Multi-resource shared-process brand).'),
    ]
    brands = {}
    for code, name, desc in brand_specs:
        brand = Brand.query.filter_by(brand_code=code).first()
        if not brand:
            brand = Brand(brand_code=code, name=name, description=desc, status='active')
            db.session.add(brand)
            db.session.flush()
        brands[code] = brand

    # Helper to get or create BrandProcess
    def get_or_create_bp(b_code: str, p_code: str) -> BrandProcess:
        b = brands[b_code]
        p = processes[p_code]
        bp = BrandProcess.query.filter_by(brand_id=b.id, process_id=p.id).first()
        if not bp:
            bp = BrandProcess(brand_id=b.id, process_id=p.id, status='active')
            db.session.add(bp)
            db.session.flush()
        return bp

    # Helper to create operating rule if none exists for bp
    def ensure_rule(
        bp: BrandProcess,
        mon=True,
        tue=True,
        wed=True,
        thu=True,
        fri=True,
        sat=True,
        sun=False,
        holidays=False,
        min_cov=1,
        weekday_overrides=None,
    ):
        existing = OperatingRule.query.filter_by(brand_process_id=bp.id, status='active').first()
        if existing:
            return existing
        rule = OperatingRule(
            brand_process_id=bp.id,
            mon=mon,
            tue=tue,
            wed=wed,
            thu=thu,
            fri=fri,
            sat=sat,
            sun=sun,
            works_on_public_holidays=holidays,
            min_coverage=min_cov,
            effective_start_date=effective_start,
            status='active',
        )
        db.session.add(rule)
        db.session.flush()
        if weekday_overrides:
            for dow, cov in weekday_overrides.items():
                db.session.add(CoverageRequirement(operating_rule_id=rule.id, day_of_week=dow, min_coverage=cov))
            db.session.flush()
        return rule

    # Helper to assign employee to bp
    def ensure_assignment(emp_code: str, bp: BrandProcess, workload: int, is_primary=True, notes=None):
        emp = employees[emp_code]
        existing = EmployeeAssignment.query.filter_by(
            employee_id=emp.id, brand_process_id=bp.id, effective_start_date=effective_start
        ).first()
        if not existing:
            existing = EmployeeAssignment(
                employee_id=emp.id,
                brand_process_id=bp.id,
                effective_start_date=effective_start,
                status='active',
                allocated_workload=workload,
                max_workload=emp.default_max_workload,
                is_primary=is_primary,
                notes=notes,
            )
            db.session.add(existing)
            db.session.flush()
        return existing

    # 6. Configure Brand-Processes, Operating Rules & Employee Allocations

    # --- 8 Single-Resource Brands (80%) ---
    # BRD-001 AuraSkin: EMP-002 handles CS, ACC, Retention + EMP-011 handles exclusive VIP Concierge (no backup!)
    # Wait: keep AuraSkin single-resource for core ops (EMP-002) and VIP Concierge handled ONLY by EMP-011
    # Actually let's give EMP-002 CS, ACC, Retention, NDR (Mon-Sat, no holidays) AND give AuraSkin VIP Concierge to EMP-011 (100%)?
    # Wait: if EMP-002 manages all 4 core processes for AuraSkin, let's make EMP-002 the sole AuraSkin specialist!
    # Wait: if EMP-002 also handles VIP Concierge on AuraSkin (25+25+20+15+15=100%), AND nobody else in the company has PROC-VIP,
    # then when EMP-002 becomes unavailable, CS/ACC/RET/NDR have cross-brand backups while AuraSkin VIP Concierge has NO eligible backup!
    bp_aura_cs = get_or_create_bp('BRD-001', 'PROC-CS')
    bp_aura_acc = get_or_create_bp('BRD-001', 'PROC-ACC')
    bp_aura_ret = get_or_create_bp('BRD-001', 'PROC-RET')
    bp_aura_vip = get_or_create_bp('BRD-001', 'PROC-VIP')
    ensure_rule(bp_aura_cs, sun=False, holidays=False, min_cov=1)
    ensure_rule(bp_aura_acc, sun=False, holidays=False, min_cov=1)
    ensure_rule(bp_aura_ret, mon=True, tue=True, wed=True, thu=True, fri=True, sat=False, sun=False, holidays=False, min_cov=1)
    ensure_rule(bp_aura_vip, sun=False, holidays=False, min_cov=1)
    ensure_assignment('EMP-002', bp_aura_cs, 35, True, 'Single-resource AuraSkin owner')
    ensure_assignment('EMP-002', bp_aura_acc, 25, True, 'Single-resource AuraSkin owner')
    ensure_assignment('EMP-002', bp_aura_ret, 20, True, 'Single-resource AuraSkin owner')
    ensure_assignment('EMP-002', bp_aura_vip, 20, True, 'Sole VIP Concierge qualified resource')

    # BRD-002 VelvetBrew: Single resource EMP-003 (CS, ACC, NDR) - Daily except public holidays (Mon-Sun excl. holidays)
    bp_vb_cs = get_or_create_bp('BRD-002', 'PROC-CS')
    bp_vb_acc = get_or_create_bp('BRD-002', 'PROC-ACC')
    bp_vb_ndr = get_or_create_bp('BRD-002', 'PROC-NDR')
    ensure_rule(bp_vb_cs, sun=True, holidays=False, min_cov=1)
    ensure_rule(bp_vb_acc, sun=False, holidays=False, min_cov=1)
    ensure_rule(bp_vb_ndr, sun=False, holidays=False, min_cov=1)
    ensure_assignment('EMP-003', bp_vb_cs, 40, True, 'Single-resource VelvetBrew owner')
    ensure_assignment('EMP-003', bp_vb_acc, 30, True, 'Single-resource VelvetBrew owner')
    ensure_assignment('EMP-003', bp_vb_ndr, 30, True, 'Single-resource VelvetBrew owner')

    # BRD-003 PeakStride: Single resource EMP-004 (CS, ACC, RET, NDR) - Mon-Sat excl. Sun & Holidays
    for p_code, wl in [('PROC-CS', 35), ('PROC-ACC', 25), ('PROC-RET', 20), ('PROC-NDR', 20)]:
        bp = get_or_create_bp('BRD-003', p_code)
        ensure_rule(bp, sun=False, holidays=False, min_cov=1)
        ensure_assignment('EMP-004', bp, wl, True, 'Single-resource PeakStride owner')

    # BRD-004 LumaHome: Single resource EMP-005 (CS, RET, NDR) - Mon-Sat
    for p_code, wl in [('PROC-CS', 40), ('PROC-RET', 30), ('PROC-NDR', 30)]:
        bp = get_or_create_bp('BRD-004', p_code)
        ensure_rule(bp, sun=False, holidays=False, min_cov=1)
        ensure_assignment('EMP-005', bp, wl, True, 'Single-resource LumaHome owner')

    # BRD-005 NourishBite: Single resource EMP-006 (CS, ACC, RET) - 7-day ops for CS, Mon-Sat for ACC/RET
    bp_nb_cs = get_or_create_bp('BRD-005', 'PROC-CS')
    bp_nb_acc = get_or_create_bp('BRD-005', 'PROC-ACC')
    bp_nb_ret = get_or_create_bp('BRD-005', 'PROC-RET')
    ensure_rule(bp_nb_cs, sun=True, holidays=True, min_cov=1)
    ensure_rule(bp_nb_acc, sun=False, holidays=False, min_cov=1)
    ensure_rule(bp_nb_ret, sun=False, holidays=False, min_cov=1)
    ensure_assignment('EMP-006', bp_nb_cs, 50, True, 'Single-resource NourishBite owner')
    ensure_assignment('EMP-006', bp_nb_acc, 25, True, 'Single-resource NourishBite owner')
    ensure_assignment('EMP-006', bp_nb_ret, 25, True, 'Single-resource NourishBite owner')

    # BRD-006 ZenThread: Single resource EMP-013 (CS, ACC, RET, NDR) - Mon-Sat
    for p_code, wl in [('PROC-CS', 35), ('PROC-ACC', 25), ('PROC-RET', 20), ('PROC-NDR', 20)]:
        bp = get_or_create_bp('BRD-006', p_code)
        ensure_rule(bp, sun=False, holidays=False, min_cov=1)
        ensure_assignment('EMP-013', bp, wl, True, 'Single-resource ZenThread owner')

    # BRD-007 BoltGear & BRD-008 PurePaws: Multi-brand single-resource specialist EMP-009 (50% BoltGear + 50% PurePaws)
    # Wait: also have EMP-020 share multi-brand across BoltGear NDR & PurePaws ACC so each brand stays lean!
    # Actually let's keep BoltGear (EMP-009 CS+ACC 50%) and PurePaws (EMP-009 CS+RET 50%) as multi-brand single-resource!
    for p_code, wl in [('PROC-CS', 30), ('PROC-ACC', 20)]:
        bp = get_or_create_bp('BRD-007', p_code)
        ensure_rule(bp, sun=False, holidays=False, min_cov=1)
        ensure_assignment('EMP-009', bp, wl, True, 'Multi-brand assignment (BoltGear)')
    for p_code, wl in [('PROC-CS', 30), ('PROC-RET', 20)]:
        bp = get_or_create_bp('BRD-008', p_code)
        ensure_rule(bp, sun=False, holidays=False, min_cov=1)
        ensure_assignment('EMP-009', bp, wl, True, 'Multi-brand assignment (PurePaws)')

    # --- 2 Multiple-Resource Brands (20%) ---
    # BRD-009 VerveWear: 3 employees handling different/shared processes + 7-day CS ops
    bp_vw_cs = get_or_create_bp('BRD-009', 'PROC-CS')
    bp_vw_acc = get_or_create_bp('BRD-009', 'PROC-ACC')
    bp_vw_ret = get_or_create_bp('BRD-009', 'PROC-RET')
    bp_vw_ndr = get_or_create_bp('BRD-009', 'PROC-NDR')
    ensure_rule(bp_vw_cs, sun=True, holidays=True, min_cov=2)  # 7 days incl. public holidays, min 2
    ensure_rule(bp_vw_acc, sun=True, holidays=False, min_cov=1)
    ensure_rule(bp_vw_ret, sun=False, holidays=False, min_cov=1)
    ensure_rule(bp_vw_ndr, sun=False, holidays=False, min_cov=1)

    # EMP-014, EMP-015, EMP-016, EMP-017, EMP-018 handle VerveWear
    ensure_assignment('EMP-014', bp_vw_cs, 60, True, 'VerveWear CS primary')
    ensure_assignment('EMP-014', bp_vw_ndr, 30, True, 'VerveWear NDR primary')
    ensure_assignment('EMP-017', bp_vw_cs, 70, True, 'VerveWear CS shared')
    ensure_assignment('EMP-019', bp_vw_cs, 60, True, 'VerveWear CS shared')
    ensure_assignment('EMP-016', bp_vw_acc, 70, True, 'VerveWear ACC dedicated')
    ensure_assignment('EMP-015', bp_vw_ret, 70, True, 'VerveWear Retention dedicated')
    ensure_assignment('EMP-018', bp_vw_ndr, 60, True, 'VerveWear NDR shared')

    # BRD-010 GlamCraft: Shared-process brand with 7-day ops, weekday-specific override (Mon min_cov=3), and backup pool
    bp_gc_cs = get_or_create_bp('BRD-010', 'PROC-CS')
    bp_gc_acc = get_or_create_bp('BRD-010', 'PROC-ACC')
    bp_gc_ret = get_or_create_bp('BRD-010', 'PROC-RET')
    bp_gc_ndr = get_or_create_bp('BRD-010', 'PROC-NDR')
    ensure_rule(bp_gc_cs, sun=True, holidays=True, min_cov=2, weekday_overrides={0: 3})  # Monday needs 3!
    ensure_rule(bp_gc_acc, sun=True, holidays=False, min_cov=1)
    ensure_rule(bp_gc_ret, sun=False, holidays=False, min_cov=1)
    ensure_rule(bp_gc_ndr, sun=True, holidays=False, min_cov=1)

    # Shared CS team (4 employees so min_cov 2-3 works smoothly even with weekly offs!)
    ensure_assignment('EMP-023', bp_gc_cs, 60, True, 'GlamCraft CS lead specialist')
    ensure_assignment('EMP-026', bp_gc_cs, 60, True, 'GlamCraft CS shared')
    ensure_assignment('EMP-027', bp_gc_cs, 60, True, 'GlamCraft CS shared')
    ensure_assignment('EMP-028', bp_gc_cs, 60, True, 'GlamCraft CS shared')
    ensure_assignment('EMP-024', bp_gc_acc, 60, True, 'GlamCraft ACC specialist')
    ensure_assignment('EMP-025', bp_gc_ret, 60, True, 'GlamCraft Retention specialist')
    ensure_assignment('EMP-029', bp_gc_ndr, 60, True, 'GlamCraft NDR specialist')
    ensure_assignment('EMP-030', bp_gc_acc, 50, False, 'GlamCraft ACC secondary/backup')
    ensure_assignment('EMP-031', bp_gc_ret, 50, False, 'GlamCraft Retention secondary/backup')
    ensure_assignment('EMP-032', bp_gc_cs, 50, False, 'GlamCraft CS floater/backup')

    # Additional floaters & cross-brand backups with remaining workload capacity (so 30+ employees have real assignments)
    ensure_assignment('EMP-001', bp_aura_cs, 30, False, 'Pod Alpha Lead CS backup')
    ensure_assignment('EMP-007', bp_vb_ndr, 40, False, 'Pod Alpha NDR backup')
    ensure_assignment('EMP-008', bp_vb_cs, 40, False, 'Pod Alpha CS backup')
    ensure_assignment('EMP-010', bp_aura_acc, 40, False, 'Pod Alpha ACC backup')
    ensure_assignment('EMP-011', bp_aura_cs, 40, False, 'Senior escalation CS backup')
    ensure_assignment('EMP-012', bp_vw_cs, 30, False, 'Pod Beta Lead CS backup')
    ensure_assignment('EMP-020', bp_vw_acc, 40, False, 'Multi-brand ACC backup')
    ensure_assignment('EMP-020', bp_gc_acc, 30, False, 'Multi-brand ACC backup')
    ensure_assignment('EMP-021', bp_vw_ret, 40, False, 'Pod Beta Retention backup')
    ensure_assignment('EMP-022', bp_gc_cs, 30, False, 'Pod Gamma Lead CS backup')

    # 7. Varied Weekly-Off Patterns across all 32 active employees (0=Mon .. 6=Sun)
    weekly_off_map = {
        'EMP-001': 6,  # Sun
        'EMP-002': 6,  # Sun
        'EMP-003': 2,  # Wed
        'EMP-004': 6,  # Sun
        'EMP-005': 6,  # Sun
        'EMP-006': 1,  # Tue
        'EMP-007': 3,  # Thu
        'EMP-008': 4,  # Fri
        'EMP-009': 6,  # Sun
        'EMP-010': 5,  # Sat
        'EMP-011': 6,  # Sun
        'EMP-012': 6,  # Sun
        'EMP-013': 6,  # Sun
        'EMP-014': 2,  # Wed
        'EMP-015': 6,  # Sun
        'EMP-016': 1,  # Tue
        'EMP-017': 3,  # Thu
        'EMP-018': 6,  # Sun
        'EMP-019': 0,  # Mon
        'EMP-020': 4,  # Fri
        'EMP-021': 5,  # Sat
        'EMP-022': 6,  # Sun
        'EMP-023': 1,  # Tue
        'EMP-024': 2,  # Wed
        'EMP-025': 6,  # Sun
        'EMP-026': 3,  # Thu
        'EMP-027': 4,  # Fri
        'EMP-028': 5,  # Sat
        'EMP-029': 0,  # Mon
        'EMP-030': 6,  # Sun
        'EMP-031': 6,  # Sun
        'EMP-032': 2,  # Wed
    }
    for emp_code, dow in weekly_off_map.items():
        emp = employees[emp_code]
        if not EmployeeWeeklyOff.query.filter_by(employee_id=emp.id, status='active').first():
            db.session.add(
                EmployeeWeeklyOff(
                    employee_id=emp.id,
                    day_of_week=dow,
                    effective_start_date=effective_start,
                    status='active',
                )
            )

    # 8. Public Holidays (in current month & upcoming)
    holiday_specs = [
        (date(today.year, today.month, 25) if today.month == 12 else date(today.year, today.month, 15),
         'Christmas Day' if today.month == 12 else 'Mid-Month Operational Holiday',
         'National public holiday - applies to non-holiday brands only.'),
        (date(2027, 1, 1), 'New Year Day', 'Global New Year public holiday.'),
        (date(2027, 1, 26), 'Republic Day', 'National holiday in India.'),
    ]
    for h_date, h_name, h_desc in holiday_specs:
        if not PublicHoliday.query.filter_by(holiday_date=h_date, name=h_name).first():
            db.session.add(
                PublicHoliday(
                    name=h_name,
                    holiday_date=h_date,
                    description=h_desc,
                    applicable_calendar='National',
                    status='active',
                )
            )

    # 9. Leaves (Approved & Pending), Comp-offs, and Unavailable Overrides
    leave_specs = [
        ('EMP-017', 'Planned Leave', date(today.year, today.month, 14), date(today.year, today.month, 15),
         'Family function', 'Approved'),
        ('EMP-027', 'Sick Leave', date(today.year, today.month, 18), date(today.year, today.month, 18),
         'Medical appointment', 'Approved'),
        ('EMP-004', 'Planned Leave', date(today.year, today.month, 22), date(today.year, today.month, 23),
         'Personal travel', 'Pending'),
        ('EMP-015', 'Casual Leave', date(today.year, today.month, 28), date(today.year, today.month, 29),
         'Year-end travel', 'Pending'),
    ]
    for emp_code, l_type, s_date, e_date, reason, l_status in leave_specs:
        emp = employees[emp_code]
        if not EmployeeLeave.query.filter_by(employee_id=emp.id, start_date=s_date, end_date=e_date).first():
            db.session.add(
                EmployeeLeave(
                    employee_id=emp.id,
                    leave_type=l_type,
                    start_date=s_date,
                    end_date=e_date,
                    reason=reason,
                    status=l_status,
                )
            )

    # Approved Comp-Off
    co_date = date(today.year, today.month, 12)
    if not EmployeeCompOff.query.filter_by(employee_id=employees['EMP-024'].id, comp_off_date=co_date).first():
        db.session.add(
            EmployeeCompOff(
                employee_id=employees['EMP-024'].id,
                comp_off_date=co_date,
                reason='Compensatory off for Black Friday weekend coverage',
                status='Approved',
            )
        )

    # Date-specific unavailability override (EMP-018 unavailable on 16th)
    ov_date = date(today.year, today.month, 16)
    if not EmployeeAvailability.query.filter_by(employee_id=employees['EMP-018'].id, date=ov_date).first():
        db.session.add(
            EmployeeAvailability(
                employee_id=employees['EMP-018'].id,
                date=ov_date,
                is_available=False,
                availability_type='unavailable',
                reason='Mandatory compliance training workshop',
            )
        )

    db.session.commit()

    # 10. Generate initial current-month roster if none exists yet
    if generate_initial_roster and Roster.query.filter_by(year=today.year, month=today.month).count() == 0:
        generate_monthly_roster(
            year=today.year,
            month=today.month,
            scope='company',
            generated_by='System Seed',
            notes='Initial baseline monthly roster generated during database setup.',
        )
        db.session.commit()

    print('Seed completed successfully:')
    print(f'  Users: {User.query.count()}')
    print(f'  Pods: {Pod.query.count()}')
    print(f'  Employees: {Employee.query.count()} (Active: {Employee.query.filter_by(employment_status="active").count()})')
    print(f'  Brands: {Brand.query.count()}')
    print(f'  Processes: {Process.query.count()}')
    print(f'  BrandProcesses: {BrandProcess.query.count()}')
    print(f'  Assignments: {EmployeeAssignment.query.count()}')
    print(f'  Operating Rules: {OperatingRule.query.count()}')
    print(f'  Rosters: {Roster.query.count()}')


if __name__ == '__main__':
    app = create_app()
    with app.app_context():
        seed_database(generate_initial_roster=True)
