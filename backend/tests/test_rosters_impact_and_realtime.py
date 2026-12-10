from app import create_app
from app.extensions import socketio


def _seed_impact_scenario(client, auth_headers):
    pod = client.post('/api/pods', json={'pod_code': 'P-CI', 'name': 'Impact Pod'}, headers=auth_headers).get_json()['pod']
    cs = client.post('/api/processes', json={'process_code': 'CS', 'name': 'Customer Support'}, headers=auth_headers).get_json()['process']
    vip = client.post('/api/processes', json={'process_code': 'VIP', 'name': 'VIP Concierge'}, headers=auth_headers).get_json()['process']

    b_single = client.post('/api/brands', json={'brand_code': 'BS1', 'name': 'SoloBrand'}, headers=auth_headers).get_json()['brand']
    b_multi = client.post('/api/brands', json={'brand_code': 'BM1', 'name': 'TeamBrand'}, headers=auth_headers).get_json()['brand']

    # Sole owner of SoloBrand (handles CS + VIP). Backup exists for CS, NO backup for VIP!
    e_solo = client.post('/api/employees', json={'employee_code': 'SOLO1', 'name': 'Solo Owner', 'email': 'solo@datastraw.com', 'designation': 'Lead', 'pod_id': pod['id'], 'joining_date': '2026-01-01'}, headers=auth_headers).get_json()['employee']
    # Backup eligible for CS
    e_backup = client.post('/api/employees', json={'employee_code': 'BCK1', 'name': 'CS Backup', 'email': 'bck@datastraw.com', 'designation': 'Agent', 'pod_id': pod['id'], 'joining_date': '2026-01-01'}, headers=auth_headers).get_json()['employee']
    # 3 TeamBrand CS staff with min_coverage=2 (leaving 2 can maintain coverage!)
    t1 = client.post('/api/employees', json={'employee_code': 'T1', 'name': 'Team 1', 'email': 't1@datastraw.com', 'designation': 'Agent', 'pod_id': pod['id'], 'joining_date': '2026-01-01'}, headers=auth_headers).get_json()['employee']
    t2 = client.post('/api/employees', json={'employee_code': 'T2', 'name': 'Team 2', 'email': 't2@datastraw.com', 'designation': 'Agent', 'pod_id': pod['id'], 'joining_date': '2026-01-01'}, headers=auth_headers).get_json()['employee']
    t3 = client.post('/api/employees', json={'employee_code': 'T3', 'name': 'Team 3', 'email': 't3@datastraw.com', 'designation': 'Agent', 'pod_id': pod['id'], 'joining_date': '2026-01-01'}, headers=auth_headers).get_json()['employee']

    client.post('/api/assignments', json={'employee_id': e_solo['id'], 'brand_id': b_single['id'], 'process_id': cs['id'], 'allocated_workload': 50, 'effective_start_date': '2026-01-01'}, headers=auth_headers)
    client.post('/api/assignments', json={'employee_id': e_solo['id'], 'brand_id': b_single['id'], 'process_id': vip['id'], 'allocated_workload': 50, 'effective_start_date': '2026-01-01'}, headers=auth_headers)
    # Give e_backup CS qualification (same process on TeamBrand with 40% load -> 60% spare capacity!)
    for te in (t1, t2, t3):
        client.post('/api/assignments', json={'employee_id': te['id'], 'brand_id': b_multi['id'], 'process_id': cs['id'], 'allocated_workload': 60, 'effective_start_date': '2026-01-01'}, headers=auth_headers)
    client.post('/api/assignments', json={'employee_id': e_backup['id'], 'brand_id': b_multi['id'], 'process_id': cs['id'], 'allocated_workload': 30, 'is_primary': False, 'effective_start_date': '2026-01-01'}, headers=auth_headers)

    client.post('/api/working-rules', json={'brand_id': b_single['id'], 'process_id': cs['id'], 'sun': False, 'min_coverage': 1, 'effective_start_date': '2026-01-01'}, headers=auth_headers)
    client.post('/api/working-rules', json={'brand_id': b_single['id'], 'process_id': vip['id'], 'sun': False, 'min_coverage': 1, 'effective_start_date': '2026-01-01'}, headers=auth_headers)
    client.post('/api/working-rules', json={'brand_id': b_multi['id'], 'process_id': cs['id'], 'sun': False, 'min_coverage': 2, 'effective_start_date': '2026-01-01'}, headers=auth_headers)

    gen = client.post('/api/rosters/generate', json={'month': 6, 'year': 2026, 'scope': 'company'}, headers=auth_headers).get_json()
    return gen['roster']['id'], e_solo, e_backup, t1, b_single, cs, vip


def test_publish_validation_revision_and_change_impact_with_csv(client, auth_headers):
    roster_id, e_solo, e_backup, t1, b_single, cs, vip = _seed_impact_scenario(client, auth_headers)

    # Roster has 0 hard conflicts initially -> can be Published!
    pub_res = client.post(f'/api/rosters/{roster_id}/publish', headers=auth_headers)
    assert pub_res.status_code == 200
    assert pub_res.get_json()['roster']['status'] == 'Published'

    # Now Solo Owner becomes unavailable on 2026-06-15 (Monday) -> creates Draft Revision & preserves Published roster!
    impact_res = client.post(
        f'/api/rosters/{roster_id}/change-impact',
        json={
            'employee_id': e_solo['id'],
            'start_date': '2026-06-15',
            'end_date': '2026-06-15',
            'unavailability_type': 'leave',
            'reason': 'Sudden medical leave',
            'apply_changes': True,
        },
        headers=auth_headers,
    )
    assert impact_res.status_code == 200
    report = impact_res.get_json()['impact_report']
    assert report['revision_created'] is True
    rev_id = report['roster_id']
    assert rev_id != roster_id

    # Original Published roster remains Published in PostgreSQL!
    orig_roster = client.get(f'/api/rosters/{roster_id}', headers=auth_headers).get_json()['roster']
    assert orig_roster['status'] == 'Published'

    # Impact report identifies CS (BACKUP_AVAILABLE) AND VIP (UNRESOLVED_COVERAGE_GAP)
    cs_item = next(i for i in report['impact_items'] if i['process_id'] == cs['id'])
    vip_item = next(i for i in report['impact_items'] if i['process_id'] == vip['id'])
    assert cs_item['impact_status'] == 'BACKUP_AVAILABLE'
    assert any(b['employee_id'] == e_backup['id'] for b in cs_item['eligible_backups'])
    assert vip_item['impact_status'] == 'UNRESOLVED_COVERAGE_GAP'
    assert len(vip_item['eligible_backups']) == 0

    # Approve CS backup replacement
    rep_res = client.post(
        f'/api/rosters/{rev_id}/apply-replacement',
        json={
            'date': '2026-06-15',
            'brand_process_id': cs_item['brand_process_id'],
            'replacement_employee_id': e_backup['id'],
            'reason': 'Approved CS backup',
        },
        headers=auth_headers,
    )
    assert rep_res.status_code == 200

    # Because VIP still has an unresolved hard conflict, publishing rev_id MUST BE BLOCKED!
    blocked_pub = client.post(f'/api/rosters/{rev_id}/publish', headers=auth_headers)
    assert blocked_pub.status_code == 422

    # Multi-employee brand case: T1 becomes unavailable on 2026-06-16 -> remaining 2 staff maintain min_coverage=2!
    team_impact = client.post(
        f'/api/rosters/{rev_id}/change-impact',
        json={
            'employee_id': t1['id'],
            'start_date': '2026-06-16',
            'end_date': '2026-06-16',
            'unavailability_type': 'leave',
            'apply_changes': False,
        },
        headers=auth_headers,
    ).get_json()['impact_report']
    assert team_impact['summary']['covered_by_remaining_team'] >= 1
    assert team_impact['summary']['unresolved_coverage_gaps'] == 0

    # CSV Export test across views
    for view in ('company', 'pod', 'brand', 'process', 'employee'):
        csv_res = client.get(f'/api/export/roster/{rev_id}/csv?view_type={view}', headers=auth_headers)
        assert csv_res.status_code == 200
        assert 'Roster ID,Roster Name' in csv_res.get_data(as_text=True)


def test_realtime_socketio_broadcast_across_sessions(app, client, auth_headers):
    sio_client_a = socketio.test_client(app, flask_test_client=client)
    sio_client_b = socketio.test_client(app, flask_test_client=client)
    assert sio_client_a.is_connected()
    assert sio_client_b.is_connected()

    # Clear initial connect messages
    sio_client_a.get_received()
    sio_client_b.get_received()

    # Trigger committed employee creation via REST API
    res = client.post(
        '/api/employees',
        json={'employee_code': 'SIO-1', 'name': 'Socket Tester', 'email': 'sio@datastraw.com', 'designation': 'Agent'},
        headers=auth_headers,
    )
    assert res.status_code == 201

    events_a = [e['name'] for e in sio_client_a.get_received()]
    events_b = [e['name'] for e in sio_client_b.get_received()]
    assert 'employee_created' in events_a
    assert 'employee_created' in events_b

    sio_client_a.disconnect()
    sio_client_b.disconnect()
