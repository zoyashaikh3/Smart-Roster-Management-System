from app.models.employee import Employee


def get_employee_max_workload(employee: Employee) -> int:
    return employee.default_max_workload if employee and employee.default_max_workload else 100


def can_accept_workload(current_workload: int, additional_workload: int, max_workload: int) -> bool:
    return (current_workload + additional_workload) <= max_workload


def calculate_entry_workload(assignments) -> int:
    return sum(a.allocated_workload for a in assignments)
