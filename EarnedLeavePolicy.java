// Rule: Minimum 5 days; only for permanent employees
public class EarnedLeavePolicy implements LeavePolicy {

    @Override
    public void validateLeave(Employee employee, LeaveRequest request) {
        if (employee instanceof ContractEmployee) {
            throw new IllegalArgumentException(
                    "Contract employees are not eligible for Earned Leave.");
        }
        if (request.getNumberOfDays() < 5) {
            throw new IllegalArgumentException(
                    "Earned Leave must be applied for a minimum of 5 days.");
        }
        if (employee.getLeaveBalance() < request.getNumberOfDays()) {
            throw new IllegalStateException(
                    "Insufficient leave balance for Earned Leave.");
        }
    }
}
