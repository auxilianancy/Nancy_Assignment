// ASSOCIATION: LeaveRequest "uses" Employee — Employee exists independently
public class LeaveRequest {
    private String requestId;
    private Employee employee;       // Association (not ownership)
    private String leaveType;        // "CASUAL", "SICK", "EARNED"
    private int numberOfDays;
    private LeaveStatus status;

    public LeaveRequest(String requestId, Employee employee,
                        String leaveType, int numberOfDays) {
        this.requestId   = requestId;
        this.employee    = employee;
        this.leaveType   = leaveType;
        this.numberOfDays = numberOfDays;
        this.status      = LeaveStatus.PENDING;
    }

    public String getRequestId()    { return requestId; }
    public Employee getEmployee()   { return employee; }
    public String getLeaveType()    { return leaveType; }
    public int getNumberOfDays()    { return numberOfDays; }
    public LeaveStatus getStatus()  { return status; }
    public void setStatus(LeaveStatus status) { this.status = status; }

    @Override
    public String toString() {
        return requestId + " | " + leaveType + " | Days: " + numberOfDays
                + " | Status: " + status;
    }
}
