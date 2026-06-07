public abstract class Employee {
    private String employeeId;
    private String name;
    protected int leaveBalance;

    public Employee(String employeeId, String name, int leaveBalance) {
        this.employeeId = employeeId;
        this.name = name;
        this.leaveBalance = leaveBalance;
    }

    public abstract int calculateMaxAllowedLeave();

    public String getEmployeeId() { return employeeId; }
    public String getName()       { return name; }
    public int getLeaveBalance()  { return leaveBalance; }

    public void deductLeave(int days) {
        this.leaveBalance -= days;
    }

    @Override
    public String toString() {
        return name + " [" + employeeId + "] | Balance: " + leaveBalance;
    }
}
