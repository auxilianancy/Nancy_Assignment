public class CasualLeavePolicy implements LeavePolicy {

    @Override
    public void validateLeave(Employee employee, LeaveRequest request) {
        if (employee instanceof ContractEmployee) {
            throw new IllegalArgumentException(
                    "Contract employees are not eligible for Casual Leave.");
        }
        if (request.getNumberOfDays() > 3) {
            throw new IllegalArgumentException(
                    "Casual Leave cannot exceed 3 days at a time.");
        }
        if (employee.getLeaveBalance() < request.getNumberOfDays()) {
            throw new IllegalStateException(
                    "Insufficient leave balance for Casual Leave.");
        }
    }
}
