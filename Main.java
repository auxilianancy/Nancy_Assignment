public class Main {
    public static void main(String[] args) {

        // Create employees
        Employee emp1 = new PermanentEmployee("P001", "Alice");
        Employee emp2 = new ContractEmployee("C001", "Bob");

        System.out.println("=== Initial State ===");
        System.out.println(emp1);
        System.out.println(emp2);

        // Setup service
        LeaveRepository repo    = new LeaveRepository();
        LeaveService     service = new LeaveService(repo);

        System.out.println("\n=== Processing Leave Requests ===");

        // Alice applies for 2 Casual leaves → should PASS
        LeaveRequest r1 = new LeaveRequest("REQ001", emp1, "CASUAL", 2);
        service.processLeave(r1);
        // Alice applies for 5 Earned leaves → should PASS
        LeaveRequest r2 = new LeaveRequest("REQ002", emp1, "EARNED", 5);
        service.processLeave(r2);

        // Bob applies for Casual leave → should FAIL (contract employee)
        LeaveRequest r3 = new LeaveRequest("REQ003", emp2, "CASUAL", 1);
        service.processLeave(r3);

        // Bob applies for Sick leave → should PASS
        LeaveRequest r4 = new LeaveRequest("REQ004", emp2, "SICK", 3);
        service.processLeave(r4);

        // Alice applies for 4 Casual leaves → should FAIL (exceeds 3-day limit)
        LeaveRequest r5 = new LeaveRequest("REQ005", emp1, "CASUAL", 4);
        service.processLeave(r5);

        System.out.println("\n=== Final State ===");
        System.out.println(emp1);
        System.out.println(emp2);

        System.out.println("\n=== All Requests in Repository ===");
        for (LeaveRequest r : repo.findAll()) {
            System.out.println(r);
        }
    }
}