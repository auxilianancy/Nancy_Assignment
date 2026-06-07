import java.util.*;
import java.util.stream.*;

public class Main {

    // Operation 10: Method reference target
    public static void printStudent(Student s) {
        System.out.println("  " + s.getStudentName() + " – " + s.getMarks());
    }

    public static void main(String[] args) {

        // ─────────────────────────────────────────────
        // OPERATION 1: Store all students in a List
        // ─────────────────────────────────────────────
        List<Student> students = new ArrayList<>(List.of(
                new Student(101, "Anu",    "Java",   82, true),
                new Student(102, "Bala",   "Java",   45, false),
                new Student(103, "Charan", "Python", 91, true),
                new Student(104, "Divya",  "Java",   67, true),
                new Student(105, "Esha",   "Python", 38, false),
                new Student(106, "Farhan", "DevOps", 74, true),
                new Student(107, "Gokul",  "DevOps", 88, true),
                new Student(108, "Hari",   "Java",   53, true),
                new Student(109, "Isha",   "Python", 79, true),
                new Student(110, "John",   "DevOps", 62, true),
                new Student(111, "Kavya",  "Java",   95, true),
                new Student(112, "Lokesh", "Python", 49, false)
        ));

        // ─────────────────────────────────────────────
        // OPERATION 2: Extract unique courses using Set
        // ─────────────────────────────────────────────
        Set<String> uniqueCourses = students.stream()
                .map(Student::getCourse)
                .collect(Collectors.toCollection(LinkedHashSet::new));

        System.out.println("=== Unique Courses (Set) ===");
        System.out.println(uniqueCourses);

        // ─────────────────────────────────────────────
        // OPERATION 3: Group students by course using Map
        // ─────────────────────────────────────────────
        Map<String, List<String>> groupedByCourse = students.stream()
                .collect(Collectors.groupingBy(
                        Student::getCourse,
                        LinkedHashMap::new,
                        Collectors.mapping(Student::getStudentName, Collectors.toList())
                ));

        System.out.println("\n=== Students Grouped by Course (Map) ===");
        groupedByCourse.forEach((course, names) ->
                System.out.println(course + " → " + names));

        // ─────────────────────────────────────────────
        // OPERATION 4: Filter passed students using Streams + Lambda
        // ─────────────────────────────────────────────
        List<Student> passedStudents = students.stream()
                .filter(s -> s.isPassed())
                .collect(Collectors.toList());

        System.out.println("\n=== Passed Students (Filtered) ===");
        String passedNames = passedStudents.stream()
                .map(Student::getStudentName)
                .collect(Collectors.joining(", "));
        System.out.println(passedNames);

        // ─────────────────────────────────────────────
        // OPERATION 5: Total, Average, Highest from passed students
        // ─────────────────────────────────────────────
        int totalMarks = passedStudents.stream()
                .mapToInt(Student::getMarks)
                .sum();

        double averageMarks = passedStudents.stream()
                .mapToInt(Student::getMarks)
                .average()
                .orElse(0.0);

        Student topScorer = passedStudents.stream()
                .max(Comparator.comparingInt(Student::getMarks))
                .orElseThrow();

        System.out.println("\n=== Total Marks of Passed Students ===");
        System.out.println(totalMarks);

        System.out.println("\n=== Average Marks of Passed Students ===");
        System.out.printf("%.1f%n", averageMarks);

        System.out.println("\n=== Highest Marks Scorer ===");
        System.out.println(topScorer.getStudentName() + " – " + topScorer.getMarks());

        // ─────────────────────────────────────────────
        // OPERATION 6: Sort passed students — Marks ↓, Name ↑
        //              Using Comparator + method reference
        // ─────────────────────────────────────────────
        List<Student> sortedPassed = passedStudents.stream()
                .sorted(
                        Comparator.comparingInt(Student::getMarks).reversed()
                                .thenComparing(Student::getStudentName)
                )
                .collect(Collectors.toList());

        System.out.println("\n=== Sorted Passed Students (Marks ↓, Name ↑) ===");
        sortedPassed.forEach(s ->
                System.out.println("  " + s.getStudentName() + " – " + s.getMarks()));

        // ─────────────────────────────────────────────
        // OPERATION 7: Course-wise total marks → Map<Course, TotalMarks>
        // ─────────────────────────────────────────────
        Map<String, Integer> courseTotalMarks = students.stream()
                .collect(Collectors.groupingBy(
                        Student::getCourse,
                        LinkedHashMap::new,
                        Collectors.summingInt(Student::getMarks)
                ));

        System.out.println("\n=== Course-wise Total Marks (Map) ===");
        courseTotalMarks.forEach((course, total) ->
                System.out.println(course + " → " + total));

        // ─────────────────────────────────────────────
        // OPERATION 8: Optional — find student with ID = 110
        // ─────────────────────────────────────────────
        Optional<Student> foundStudent = students.stream()
                .filter(s -> s.getStudentId() == 110)
                .findFirst();

        System.out.println("\n=== Optional Search Result (studentId = 110) ===");
        foundStudent.ifPresentOrElse(
                s -> System.out.println("Student found: "
                        + s.getStudentName() + " – " + s.getCourse() + " – " + s.getMarks()),
                ()  -> System.out.println("Student not found.")
        );

        // ─────────────────────────────────────────────
        // OPERATION 9: Functional Interface — filter marks ≥ 75
        // ─────────────────────────────────────────────
        StudentFilter highScorer = s -> s.getMarks() >= 75;

        List<Student> highScorerList = students.stream()
                .filter(s -> highScorer.test(s))
                .sorted(Comparator.comparingInt(Student::getMarks).reversed())
                .collect(Collectors.toList());

        System.out.println("\n=== Students with Marks ≥ 75 (Functional Interface Filter) ===");
        highScorerList.forEach(s ->
                System.out.println("  " + s.getStudentName() + " – " + s.getMarks()));

        // ─────────────────────────────────────────────
        // OPERATION 10: Method Reference to print sorted passed list
        // ─────────────────────────────────────────────
        System.out.println("\n=== Final Report Printed Using Method Reference ===");
        sortedPassed.forEach(Main::printStudent);
    }
}
