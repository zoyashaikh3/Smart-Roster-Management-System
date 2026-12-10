from app.services.date_generator import get_month_dates


def _setup_core_entities(client, auth_headers):
    pod = client.post('/api/pods', json={'pod_code': 'P1', 'name': 'Pod 1'}, headers=auth_headers).get_json()['pod']
    cs = client.post('/api/processes', json={'process_code': 'CS', 'name': 'Customer Support'}, headers=auth_headers).get_json()['process']
    acc = client.post('/api/processes', json={'process_code': 'ACC', 'name': 'ACC'}, headers=auth_headers).get_json()['process']
    ret = client.post('/api/processes', json={'process_code': 'RET', 'name': 'Retention'}, headers=auth_headers).get_json()['process']
    return pod, cs, acc, ret


def test_month_lengths_and_leap_year_february(client, auth_headers):
    assert len(get_month_dates(2024, 2)) == 29  # Leap year
    assert len(get_month_dates(2025, 2)) == 28  # Non-leap year
    assert len(get_month_dates(2026, 4)) == 30
    assert len(get_month_dates(2026, 12)) == 31


def test_single_resource_vs_shared_process_rules_holidays_and_leaves(client, auth_headers):
    pod, cs, acc, ret = _setup_core_entities(client, auth_headers)

    # Single-resource brand (Brand S): Mon-Sat, closed on public holidays
    brand_s = client.post('/api/brands', json={'brand_code': 'BS', 'name': 'SingleBrand'}, headers=auth_headers).get_json()['brand']
    # Shared-process brand (Brand M): 7 days including holidays, min_coverage=2
    brand_m = client.post('/api/brands', json={'brand_code': 'BM', 'name': 'MultiBrand'}, headers=auth_headers).get_json()['brand']

    emp_s = client.post(
        '/api/employees',
        json={'employee_code': 'ES1', 'name': 'Single Owner', 'email': 'es1@datastraw.com', 'designation': 'Spec', 'pod_id': pod['id'], 'joining_date': '2024-01-01'},
        headers=auth_headers,
    ).get_json()['employee']

    shared_emps = []
    for i in range(1, 4):
        e = client.post(
            '/api/employees',
            json={'employee_code': f'EM{i}', 'name': f'Shared {i}', 'email': f'em{i}@datastraw.com', 'designation': 'Agent', 'pod_id': pod['id'], 'joining_date': '2024-01-01'},
            headers=auth_headers,
        ).get_json()['employee']
        shared_emps.append(e)

    # Employee joining mid-month (Feb 15, 2024)
    mid_emp = client.post(
        '/api/employees',
        json={'employee_code': 'EMID', 'name': 'Mid Month Joiner', 'email': 'mid@datastraw.com', 'designation': 'Agent', 'pod_id': pod['id'], 'joining_date': '2024-02-15'},
        headers=auth_headers,
    ).get_json()['employee']

    # Single resource assignments (CS + ACC)
    client.post('/api/assignments', json={'employee_id': emp_s['id'], 'brand_id': brand_s['id'], 'process_id': cs['id'], 'allocated_workload': 50, 'effective_start_date': '2024-01-01'}, headers=auth_headers)
    client.post('/api/assignments', json={'employee_id': emp_s['id'], 'brand_id': brand_s['id'], 'process_id': acc['id'], 'allocated_workload': 50, 'effective_start_date': '2024-01-01'}, headers=auth_headers)

    # Shared process assignments
    for e in shared_emps:
        client.post('/api/assignments', json={'employee_id': e['id'], 'brand_id': brand_m['id'], 'process_id': cs['id'], 'allocated_workload': 80, 'effective_start_date': '2024-01-01'}, headers=auth_headers)

    # Effective-date-bounded assignment for mid_emp (Feb 15 - Feb 20)
    client.post('/api/assignments', json={'employee_id': mid_emp['id'], 'brand_id': brand_m['id'], 'process_id': ret['id'], 'allocated_workload': 50, 'effective_start_date': '2024-02-15', 'effective_end_date': '2024-02-20'}, headers=auth_headers)

    # Working rules
    client.post('/api/working-rules', json={'brand_id': brand_s['id'], 'process_id': cs['id'], 'sun': False, 'works_on_public_holidays': False, 'min_coverage': 1, 'effective_start_date': '2024-01-01'}, headers=auth_headers)
    client.post('/api/working-rules', json={'brand_id': brand_s['id'], 'process_id': acc['id'], 'sun': False, 'works_on_public_holidays': False, 'min_coverage': 1, 'effective_start_date': '2024-01-01'}, headers=auth_headers)
    client.post('/api/working-rules', json={'brand_id': brand_m['id'], 'process_id': cs['id'], 'sun': True, 'works_on_public_holidays': True, 'min_coverage': 2, 'effective_start_date': '2024-01-01'}, headers=auth_headers)

    # Weekly offs: emp_s Sunday; shared_emps varied (Tue, Wed, Thu)
    client.post('/api/weekly-offs', json={'employee_id': emp_s['id'], 'day_of_week': 6, 'effective_start_date': '2024-01-01'}, headers=auth_headers)
    for idx, e in enumerate(shared_emps):
        client.post('/api/weekly-offs', json={'employee_id': e['id'], 'day_of_week': idx + 1, 'effective_start_date': '2024-01-01'}, headers=auth_headers)

    # Public Holiday on 2024-02-10 (Saturday)
    client.post('/api/public-holidays', json={'name': 'Test Holiday', 'holiday_date': '2024-02-10'}, headers=auth_headers)

    # Approved leave spanning month boundary (2024-01-30 to 2024-02-02) for shared_emps[0]
    client.post('/api/leaves', json={'employee_id': shared_emps[0]['id'], 'leave_type': 'Planned Leave', 'start_date': '2024-01-30', 'end_date': '2024-02-02', 'status': 'Approved'}, headers=auth_headers)
    # Pending leave on 2024-02-05 should NOT block scheduling!
    client.post('/api/leaves', json={'employee_id': emp_s['id'], 'leave_type': 'Planned Leave', 'start_date': '2024-02-05', 'end_date': '2024-02-05', 'status': 'Pending'}, headers=auth_headers)
    # Approved comp-off on 2024-02-07 for shared_emps[1]
    client.post('/api/comp-offs', json={'employee_id': shared_emps[1]['id'], 'comp_off_date': '2024-02-07', 'status': 'Approved'}, headers=auth_headers)

    # Generate Leap-Year Feb 2024 roster
    gen_res = client.post('/api/rosters/generate', json={'month': 2, 'year': 2024, 'scope': 'company'}, headers=auth_headers)
    assert gen_res.status_code == 201
    roster_id = gen_res.get_json()['roster']['id']

    detail = client.get(f'/api/rosters/{roster_id}', headers=auth_headers).get_json()
    assert len(detail['dates']) == 29

    entries = detail['entries']
    def get_entry(eid, iso):
        return next(x for x in entries if x['employee_id'] == eid and x['roster_date'] == iso)

    # Pending leave did NOT block emp_s on Feb 5 (Monday)
    e_feb5 = get_entry(emp_s['id'], '2024-02-05')
    assert e_feb5['status'] == 'Working'
    assert len(e_feb5['assignments']) == 2  # CS + ACC on one Working entry!

    # Public holiday Feb 10: SingleBrand closed -> emp_s is Public Holiday; MultiBrand open -> shared_emps work!
    assert get_entry(emp_s['id'], '2024-02-10')['status'] == 'Public Holiday'
    m_cov_feb10 = next(c for c in detail['coverage'] if c['date'] == '2024-02-10' and c['brand_id'] == brand_m['id'] and c['process_id'] == cs['id'])
    assert m_cov_feb10['actual_coverage'] >= 2

    # Approved leave across month boundary blocked Feb 1 & Feb 2
    assert get_entry(shared_emps[0]['id'], '2024-02-01')['status'] == 'Leave'
    assert get_entry(shared_emps[0]['id'], '2024-02-02')['status'] == 'Leave'

    # Approved comp-off blocked Feb 7
    assert get_entry(shared_emps[1]['id'], '2024-02-07')['status'] == 'Comp-Off'

    # Mid-month joiner unavailable before Feb 15
    assert get_entry(mid_emp['id'], '2024-02-10')['status'] == 'Unavailable'


def test_incompatible_overlapping_process_detection(client, auth_headers):
    pod = client.post('/api/pods', json={'pod_code': 'PI', 'name': 'Pod I'}, headers=auth_headers).get_json()['pod']
    p1 = client.post('/api/processes', json={'process_code': 'INB', 'name': 'Inbound Voice', 'incompatible_group': 'EXCLUSIVE_VOICE'}, headers=auth_headers).get_json()['process']
    p2 = client.post('/api/processes', json={'process_code': 'OUT', 'name': 'Outbound Voice', 'incompatible_group': 'EXCLUSIVE_VOICE'}, headers=auth_headers).get_json()['process']
    brand = client.post('/api/brands', json={'brand_code': 'BI', 'name': 'Brand I'}, headers=auth_headers).get_json()['brand']
    emp = client.post('/api/employees', json={'employee_code': 'EI1', 'name': 'Emp I', 'email': 'ei1@datastraw.com', 'designation': 'Agent', 'pod_id': pod['id'], 'joining_date': '2026-01-01'}, headers=auth_headers).get_json()['employee']

    client.post('/api/assignments', json={'employee_id': emp['id'], 'brand_id': brand['id'], 'process_id': p1['id'], 'allocated_workload': 50, 'effective_start_date': '2026-01-01'}, headers=auth_headers)
    client.post('/api/assignments', json={'employee_id': emp['id'], 'brand_id': brand['id'], 'process_id': p2['id'], 'allocated_workload': 50, 'effective_start_date': '2026-01-01'}, headers=auth_headers)
    client.post('/api/working-rules', json={'brand_id': brand['id'], 'process_id': p1['id'], 'sun': False, 'min_coverage': 1, 'effective_start_date': '2026-01-01'}, headers=auth_headers)
    client.post('/api/working-rules', json={'brand_id': brand['id'], 'process_id': p2['id'], 'sun': False, 'min_coverage': 1, 'effective_start_date': '2026-01-01'}, headers=auth_headers)

    gen = client.post('/api/rosters/generate', json={'month': 3, 'year': 2026, 'scope': 'company'}, headers=auth_headers).get_json()
    roster_id = gen['roster']['id']
    # Algorithm refused to overlap incompatible processes on the same employee -> coverage gap detected!
    conflicts = client.get(f'/api/rosters/{roster_id}/conflicts', headers=auth_headers).get_json()['conflicts']
    assert any(c['conflict_type'] in ('NO_AVAILABLE_EMPLOYEES', 'INSUFFICIENT_STAFFING') for c in conflicts)

    # Manually force both incompatible processes onto one entry -> INCOMPATIBLE_PROCESS_OVERLAP detected!
    detail = client.get(f'/api/rosters/{roster_id}', headers=auth_headers).get_json()
    bps = client.get('/api/brand-processes', headers=auth_headers).get_json()['brand_processes']
    monday_entry = next(e for e in detail['entries'] if e['roster_date'] == '2026-03-02')
    upd = client.put(
        f'/api/rosters/{roster_id}/entries/{monday_entry["id"]}',
        json={'status': 'Working', 'brand_process_ids': [bp['id'] for bp in bps], 'reason': 'Test overlap', 'allow_conflicts': True},
        headers=auth_headers,
    ).get_json()
    assert any(c['conflict_type'] == 'INCOMPATIBLE_PROCESS_OVERLAP' for c in upd['validation']['conflicts'])
