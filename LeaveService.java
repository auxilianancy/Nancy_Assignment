import java.util.HashMap;
import java.util.Map;

// COMPOSITION: LeaveService OWNS its LeavePolicies — policies are created inside
// and cannot exist without the service (tight coupling by design)
public class LeaveService {

    private Map<String, LeavePolicy> policies; // Composition
    private LeaveRepository repository;

    public LeaveService(LeaveRepository repository) {
        this.repository = repository;

        // Policies are created and owned by LeaveService (Composition)
        this.policies = new HashMap<>();
        policies.put("CASUAL", new CasualLeavePolicy());
        policies.put("SICK",   new SickLeavePolicy());
        policies.put("EARNED", new EarnedLeavePolicy());
    }

    public void processLeave(LeaveRequest request) {
        String leaveType = request.getLeaveType().toUpperCase();
        LeavePolicy policy = policies.get(leaveType);

        if (policy == null) {
            request.setStatus(LeaveStatus.REJECTED);
            System.out.println("Unknown leave type: " + leaveType + ". Request REJECTED.");
            repository.save(request);
            return;
        }

        try {
            // Step 1: Validate using the appropriate policy
            policy.validateLeave(request.getEmployee(), request);

            // Step 2: Deduct balance
            request.getEmployee().deductLeave(request.getNumberOfDays());

            // Step 3: Approve
            request.setStatus(LeaveStatus.APPROVED);
            System.out.println("Leave APPROVED: " + request);

        } catch (IllegalArgumentException | IllegalStateException e) {
            // Step 3 (on failure): Reject with reason
            request.setStatus(LeaveStatus.REJECTED);
            System.out.println("Leave REJECTED: " + e.getMessage());
        }

        // Step 4: Persist
        repository.save(request);
    }
}

