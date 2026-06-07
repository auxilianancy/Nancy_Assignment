// Rule: Max 7 sick leaves; requires at least 1 day
public class SickLeavePolicy implements LeavePolicy {

    @Override
    public void validateLeave(Employee employee, LeaveRequest request) {
        if (request.getNumberOfDays() < 1) {
            throw new IllegalArgumentException(
                    "Sick Leave must be at least 1 day.");
        }
        if (request.getNumberOfDays() > 7) {
            throw new IllegalArgumentException(
                    "Sick Leave cannot exceed 7 consecutive days without medical review.");
        }
        if (employee.getLeaveBalance() < request.getNumberOfDays()) {
            throw new IllegalStateException(
                    "Insufficient leave balance for Sick Leave.");
        }
    }
}
