import java.util.ArrayList;
import java.util.List;

// AGGREGATION: Repository holds a List<LeaveRequest>
// The requests exist independently and can be passed around
public class LeaveRepository {
    private List<LeaveRequest> leaveRequests; // Aggregation

    public LeaveRepository() {
        this.leaveRequests = new ArrayList<>();
    }

    public void save(LeaveRequest request) {
        leaveRequests.add(request);
    }

    public List<LeaveRequest> findAll() {
        return leaveRequests;
    }

    public List<LeaveRequest> findByEmployee(String employeeId) {
        List<LeaveRequest> result = new ArrayList<>();
        for (LeaveRequest r : leaveRequests) {
            if (r.getEmployee().getEmployeeId().equals(employeeId)) {
                result.add(r);
            }
        }
        return result;
    }
}

