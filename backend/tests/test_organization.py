from datetime import date


def test_employee_crud_and_deactivation_preserves_history(client, auth_headers):
    # Create Pod
    pod_res = client.post('/api/pods', json={'pod_code': 'POD-T1', 'name': 'Test Pod'}, headers=auth_headers)
    assert pod_res.status_code == 201
    pod_id = pod_res.get_json()['pod']['id']

    # Invalid email rejected
    bad_emp = client.post(
        '/api/employees',
        json={'employee_code': 'E-1', 'name': 'Bad Email', 'email': 'not-an-email', 'designation': 'Agent'},
        headers=auth_headers,
    )
    assert bad_emp.status_code == 400

    # Create employee
    emp_res = client.post(
        '/api/employees',
        json={
            'employee_code': 'EMP-T01',
            'name': 'Alice Tester',
            'email': 'alice@datastraw.com',
            'designation': 'CX Specialist',
            'pod_id': pod_id,
            'joining_date': '2026-01-01',
        },
        headers=auth_headers,
    )
    assert emp_res.status_code == 201
    emp_id = emp_res.get_json()['employee']['id']

    # Duplicate Employee ID rejected
    dup_res = client.post(
        '/api/employees',
        json={
            'employee_code': 'EMP-T01',
            'name': 'Dup',
            'email': 'dup@datastraw.com',
            'designation': 'CX',
        },
        headers=auth_headers,
    )
    assert dup_res.status_code == 409

    # Edit employee
    upd_res = client.put(
        f'/api/employees/{emp_id}',
        json={'designation': 'Senior CX Specialist', 'contact_number': '+91-9999999999'},
        headers=auth_headers,
    )
    assert upd_res.status_code == 200
    assert upd_res.get_json()['employee']['designation'] == 'Senior CX Specialist'

    # Create Brand & Process & Assignment
    b_res = client.post('/api/brands', json={'brand_code': 'B-1', 'name': 'TestBrand'}, headers=auth_headers)
    p_res = client.post('/api/processes', json={'process_code': 'P-1', 'name': 'Customer Support'}, headers=auth_headers)
    b_id = b_res.get_json()['brand']['id']
    p_id = p_res.get_json()['process']['id']

    a_res = client.post(
        '/api/assignments',
        json={'employee_id': emp_id, 'brand_id': b_id, 'process_id': p_id, 'allocated_workload': 50},
        headers=auth_headers,
    )
    assert a_res.status_code == 201

    # Deactivate employee -> should deactivate assignments & reject new allocations
    deact_res = client.post(f'/api/employees/{emp_id}/deactivate', json={}, headers=auth_headers)
    assert deact_res.status_code == 200
    assert deact_res.get_json()['employee']['employment_status'] == 'inactive'

    blocked_assign = client.post(
        '/api/assignments',
        json={'employee_id': emp_id, 'brand_id': b_id, 'process_id': p_id, 'allocated_workload': 20},
        headers=auth_headers,
    )
    assert blocked_assign.status_code == 400


def test_pod_lead_uniqueness_and_brand_process_reuse(client, auth_headers):
    e1 = client.post(
        '/api/employees',
        json={'employee_code': 'E-101', 'name': 'Lead One', 'email': 'l1@datastraw.com', 'designation': 'Lead'},
        headers=auth_headers,
    ).get_json()['employee']['id']

    p1 = client.post(
        '/api/pods',
        json={'pod_code': 'POD-A', 'name': 'Pod A', 'lead_employee_id': e1},
        headers=auth_headers,
    )
    assert p1.status_code == 201

    # Same employee cannot lead a second active pod simultaneously
    p2 = client.post(
        '/api/pods',
        json={'pod_code': 'POD-B', 'name': 'Pod B', 'lead_employee_id': e1},
        headers=auth_headers,
    )
    assert p2.status_code == 400

    # Reusable process across multiple brands
    proc = client.post('/api/processes', json={'process_code': 'CS', 'name': 'Customer Support'}, headers=auth_headers).get_json()['process']
    b1 = client.post('/api/brands', json={'brand_code': 'BR1', 'name': 'Brand One', 'process_ids': [proc['id']]}, headers=auth_headers).get_json()['brand']
    b2 = client.post('/api/brands', json={'brand_code': 'BR2', 'name': 'Brand Two', 'process_ids': [proc['id']]}, headers=auth_headers).get_json()['brand']
    assert b1['process_count'] == 1
    assert b2['process_count'] == 1


def test_workload_limits_and_multi_process_unique_employee_count(client, auth_headers):
    emp = client.post(
        '/api/employees',
        json={
            'employee_code': 'E-WL',
            'name': 'Multi Process Staff',
            'email': 'wl@datastraw.com',
            'designation': 'Specialist',
            'default_max_workload': 100,
        },
        headers=auth_headers,
    ).get_json()['employee']

    b1 = client.post('/api/brands', json={'brand_code': 'BW1', 'name': 'Brand W1'}, headers=auth_headers).get_json()['brand']
    b2 = client.post('/api/brands', json={'brand_code': 'BW2', 'name': 'Brand W2'}, headers=auth_headers).get_json()['brand']
    p1 = client.post('/api/processes', json={'process_code': 'CS', 'name': 'CS'}, headers=auth_headers).get_json()['process']
    p2 = client.post('/api/processes', json={'process_code': 'ACC', 'name': 'ACC'}, headers=auth_headers).get_json()['process']
    p3 = client.post('/api/processes', json={'process_code': 'RET', 'name': 'RET'}, headers=auth_headers).get_json()['process']

    # Assign 40% + 30% on Brand W1 + 30% on Brand W2 = 100%
    assert client.post('/api/assignments', json={'employee_id': emp['id'], 'brand_id': b1['id'], 'process_id': p1['id'], 'allocated_workload': 40, 'effective_start_date': '2026-01-01'}, headers=auth_headers).status_code == 201
    assert client.post('/api/assignments', json={'employee_id': emp['id'], 'brand_id': b1['id'], 'process_id': p2['id'], 'allocated_workload': 30, 'effective_start_date': '2026-01-01'}, headers=auth_headers).status_code == 201
    assert client.post('/api/assignments', json={'employee_id': emp['id'], 'brand_id': b2['id'], 'process_id': p3['id'], 'allocated_workload': 30, 'effective_start_date': '2026-01-01'}, headers=auth_headers).status_code == 201

    # Exceeding 100% workload fails
    over = client.post('/api/assignments', json={'employee_id': emp['id'], 'brand_id': b2['id'], 'process_id': p1['id'], 'allocated_workload': 10, 'effective_start_date': '2026-01-01'}, headers=auth_headers)
    assert over.status_code == 400

    # Dashboard brand allocation counts the same employee as 1 unique employee, NOT 2
    dash = client.get('/api/dashboard/summary', headers=auth_headers).get_json()
    bw1_alloc = next(b for b in dash['brand_allocation'] if b['brand_id'] == b1['id'])
    assert bw1_alloc['unique_employee_count'] == 1
    assert bw1_alloc['process_count'] == 2
