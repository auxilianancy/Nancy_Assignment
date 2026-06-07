public class ContractEmployee extends Employee {

    public ContractEmployee(String employeeId, String name) {
        super(employeeId, name, 10); // starts with max balance
    }

    @Override
    public int calculateMaxAllowedLeave() {
        return 10; // Business Rule: Contract → 10 leaves/year
    }
}