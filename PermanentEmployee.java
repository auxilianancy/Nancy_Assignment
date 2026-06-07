public class PermanentEmployee extends Employee {

    public PermanentEmployee(String employeeId, String name) {
        super(employeeId, name, 20); // starts with max balance
    }

    @Override
    public int calculateMaxAllowedLeave() {
        return 20; // Business Rule: Permanent → 20 leaves/year
    }
}
