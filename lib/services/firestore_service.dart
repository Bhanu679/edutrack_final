import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Firestore service for managing students, sections, attendance, and marks
class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ============================================================================
  // STUDENT OPERATIONS
  // ============================================================================

  /// Add a new student to Firestore
  ///
  /// [studentData] - Map containing student information (name, email, class, section, etc.)
  /// Returns the student document ID
  Future<String> addStudent(Map<String, dynamic> studentData) async {
    try {
      // Validate required fields
      if (studentData['name'] == null ||
          studentData['name'].toString().trim().isEmpty) {
        throw 'Student name is required';
      }
      if (studentData['email'] == null ||
          studentData['email'].toString().trim().isEmpty) {
        throw 'Student email is required';
      }
      if (studentData['class'] == null ||
          studentData['class'].toString().trim().isEmpty) {
        throw 'Class is required';
      }
      if (studentData['section'] == null ||
          studentData['section'].toString().trim().isEmpty) {
        throw 'Section is required';
      }

      // Add timestamps
      studentData['createdAt'] = FieldValue.serverTimestamp();
      studentData['updatedAt'] = FieldValue.serverTimestamp();

      // Add student to Firestore
      DocumentReference docRef = await _firestore
          .collection('students')
          .add(studentData);

      debugPrint('Student added successfully: ${docRef.id}');
      return docRef.id;
    } on FirebaseException catch (e) {
      debugPrint('FirebaseException in addStudent: ${e.code} - ${e.message}');
      throw 'Failed to add student: ${e.message ?? e.code}';
    } catch (e) {
      debugPrint('Error in addStudent: $e');
      throw 'Failed to add student: ${e.toString()}';
    }
  }

  /// Update an existing student
  ///
  /// [studentId] - Document ID of the student to update
  /// [studentData] - Map containing updated student information
  Future<void> updateStudent(
    String studentId,
    Map<String, dynamic> studentData,
  ) async {
    try {
      if (studentId.trim().isEmpty) {
        throw 'Student ID is required';
      }

      // Add updated timestamp
      studentData['updatedAt'] = FieldValue.serverTimestamp();

      // Update student document
      await _firestore
          .collection('students')
          .doc(studentId)
          .update(studentData);

      debugPrint('Student updated successfully: $studentId');
    } on FirebaseException catch (e) {
      debugPrint(
        'FirebaseException in updateStudent: ${e.code} - ${e.message}',
      );
      throw 'Failed to update student: ${e.message ?? e.code}';
    } catch (e) {
      debugPrint('Error in updateStudent: $e');
      throw 'Failed to update student: ${e.toString()}';
    }
  }

  /// Delete a student
  ///
  /// [studentId] - Document ID of the student to delete
  Future<void> deleteStudent(String studentId) async {
    try {
      if (studentId.trim().isEmpty) {
        throw 'Student ID is required';
      }

      // Delete student document
      await _firestore.collection('students').doc(studentId).delete();

      debugPrint('Student deleted successfully: $studentId');
    } on FirebaseException catch (e) {
      debugPrint(
        'FirebaseException in deleteStudent: ${e.code} - ${e.message}',
      );
      throw 'Failed to delete student: ${e.message ?? e.code}';
    } catch (e) {
      debugPrint('Error in deleteStudent: $e');
      throw 'Failed to delete student: ${e.toString()}';
    }
  }

  /// Get students by class and section
  ///
  /// [className] - Name of the class
  /// [sectionName] - Name of the section
  /// Returns list of student documents
  Future<List<Map<String, dynamic>>> getStudentsByClassAndSection(
    String className,
    String sectionName,
  ) async {
    try {
      if (className.trim().isEmpty) {
        throw 'Class name is required';
      }
      if (sectionName.trim().isEmpty) {
        throw 'Section name is required';
      }

      // Query students by class and section
      QuerySnapshot querySnapshot = await _firestore
          .collection('students')
          .where('class', isEqualTo: className.trim())
          .where('section', isEqualTo: sectionName.trim())
          .orderBy('name')
          .get();

      // Convert documents to list of maps
      List<Map<String, dynamic>> students = querySnapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id; // Include document ID
        return data;
      }).toList();

      debugPrint(
        'Retrieved ${students.length} students for class $className, section $sectionName',
      );
      return students;
    } on FirebaseException catch (e) {
      debugPrint(
        'FirebaseException in getStudentsByClassAndSection: ${e.code} - ${e.message}',
      );
      throw 'Failed to retrieve students: ${e.message ?? e.code}';
    } catch (e) {
      debugPrint('Error in getStudentsByClassAndSection: $e');
      throw 'Failed to retrieve students: ${e.toString()}';
    }
  }

  /// Get a single student by ID
  ///
  /// [studentId] - Document ID of the student
  /// Returns student data or null if not found
  Future<Map<String, dynamic>?> getStudentById(String studentId) async {
    try {
      if (studentId.trim().isEmpty) {
        throw 'Student ID is required';
      }

      DocumentSnapshot doc = await _firestore
          .collection('students')
          .doc(studentId)
          .get();

      if (!doc.exists) {
        return null;
      }

      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      data['id'] = doc.id;
      return data;
    } on FirebaseException catch (e) {
      debugPrint(
        'FirebaseException in getStudentById: ${e.code} - ${e.message}',
      );
      throw 'Failed to retrieve student: ${e.message ?? e.code}';
    } catch (e) {
      debugPrint('Error in getStudentById: $e');
      throw 'Failed to retrieve student: ${e.toString()}';
    }
  }

  // ============================================================================
  // SECTION OPERATIONS
  // ============================================================================

  /// Add a new section
  ///
  /// [sectionData] - Map containing section information (className, sectionName, etc.)
  /// Returns the section document ID
  Future<String> addSection(Map<String, dynamic> sectionData) async {
    try {
      // Validate required fields
      if (sectionData['className'] == null ||
          sectionData['className'].toString().trim().isEmpty) {
        throw 'Class name is required';
      }
      if (sectionData['sectionName'] == null ||
          sectionData['sectionName'].toString().trim().isEmpty) {
        throw 'Section name is required';
      }

      // Check if section already exists
      QuerySnapshot existing = await _firestore
          .collection('sections')
          .where(
            'className',
            isEqualTo: sectionData['className'].toString().trim(),
          )
          .where(
            'sectionName',
            isEqualTo: sectionData['sectionName'].toString().trim(),
          )
          .get();

      if (existing.docs.isNotEmpty) {
        throw 'Section already exists for this class';
      }

      // Add timestamps
      sectionData['createdAt'] = FieldValue.serverTimestamp();
      sectionData['updatedAt'] = FieldValue.serverTimestamp();

      // Add section to Firestore
      DocumentReference docRef = await _firestore
          .collection('sections')
          .add(sectionData);

      debugPrint('Section added successfully: ${docRef.id}');
      return docRef.id;
    } on FirebaseException catch (e) {
      debugPrint('FirebaseException in addSection: ${e.code} - ${e.message}');
      throw 'Failed to add section: ${e.message ?? e.code}';
    } catch (e) {
      debugPrint('Error in addSection: $e');
      throw 'Failed to add section: ${e.toString()}';
    }
  }

  /// Delete a section
  ///
  /// [sectionId] - Document ID of the section to delete
  Future<void> deleteSection(String sectionId) async {
    try {
      if (sectionId.trim().isEmpty) {
        throw 'Section ID is required';
      }

      // Delete section document
      await _firestore.collection('sections').doc(sectionId).delete();

      debugPrint('Section deleted successfully: $sectionId');
    } on FirebaseException catch (e) {
      debugPrint(
        'FirebaseException in deleteSection: ${e.code} - ${e.message}',
      );
      throw 'Failed to delete section: ${e.message ?? e.code}';
    } catch (e) {
      debugPrint('Error in deleteSection: $e');
      throw 'Failed to delete section: ${e.toString()}';
    }
  }

  /// Get sections by class
  ///
  /// [className] - Name of the class
  /// Returns list of section documents
  Future<List<Map<String, dynamic>>> getSectionsByClass(
    String className,
  ) async {
    try {
      if (className.trim().isEmpty) {
        throw 'Class name is required';
      }

      // Query sections by class
      QuerySnapshot querySnapshot = await _firestore
          .collection('sections')
          .where('className', isEqualTo: className.trim())
          .orderBy('sectionName')
          .get();

      // Convert documents to list of maps
      List<Map<String, dynamic>> sections = querySnapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();

      debugPrint('Retrieved ${sections.length} sections for class $className');
      return sections;
    } on FirebaseException catch (e) {
      debugPrint(
        'FirebaseException in getSectionsByClass: ${e.code} - ${e.message}',
      );
      throw 'Failed to retrieve sections: ${e.message ?? e.code}';
    } catch (e) {
      debugPrint('Error in getSectionsByClass: $e');
      throw 'Failed to retrieve sections: ${e.toString()}';
    }
  }

  /// Get all unique classes
  ///
  /// Returns list of unique class names
  Future<List<String>> getAllClasses() async {
    try {
      // Query all sections
      QuerySnapshot querySnapshot = await _firestore
          .collection('sections')
          .get();

      // Extract unique class names
      Set<String> classNames = {};
      for (var doc in querySnapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        if (data['className'] != null) {
          classNames.add(data['className'].toString());
        }
      }

      List<String> classes = classNames.toList()..sort();
      debugPrint('Retrieved ${classes.length} unique classes');
      return classes;
    } on FirebaseException catch (e) {
      debugPrint(
        'FirebaseException in getAllClasses: ${e.code} - ${e.message}',
      );
      throw 'Failed to retrieve classes: ${e.message ?? e.code}';
    } catch (e) {
      debugPrint('Error in getAllClasses: $e');
      throw 'Failed to retrieve classes: ${e.toString()}';
    }
  }

  // ============================================================================
  // ATTENDANCE OPERATIONS
  // ============================================================================

  /// Mark attendance for a student
  ///
  /// [attendanceData] - Map containing attendance information (studentId, date, status, etc.)
  /// Returns the attendance document ID
  Future<String> markAttendance(Map<String, dynamic> attendanceData) async {
    try {
      // Validate required fields
      if (attendanceData['studentId'] == null ||
          attendanceData['studentId'].toString().trim().isEmpty) {
        throw 'Student ID is required';
      }
      if (attendanceData['date'] == null) {
        throw 'Date is required';
      }
      if (attendanceData['status'] == null ||
          attendanceData['status'].toString().trim().isEmpty) {
        throw 'Attendance status is required';
      }

      // Validate status
      String status = attendanceData['status'].toString().toLowerCase();
      if (!['present', 'absent', 'late', 'excused'].contains(status)) {
        throw 'Invalid attendance status. Must be: present, absent, late, or excused';
      }

      String studentId = attendanceData['studentId'].toString().trim();
      DateTime date = attendanceData['date'] is Timestamp
          ? (attendanceData['date'] as Timestamp).toDate()
          : attendanceData['date'] as DateTime;

      // Format date to compare (year-month-day)
      String dateKey =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

      // Check if attendance already marked for this student on this date
      QuerySnapshot existing = await _firestore
          .collection('attendance')
          .where('studentId', isEqualTo: studentId)
          .where('dateKey', isEqualTo: dateKey)
          .get();

      DocumentReference docRef;

      if (existing.docs.isNotEmpty) {
        // Update existing attendance
        docRef = existing.docs.first.reference;
        attendanceData['updatedAt'] = FieldValue.serverTimestamp();
        attendanceData['dateKey'] = dateKey;
        await docRef.update(attendanceData);
        debugPrint('Attendance updated for student $studentId on $dateKey');
      } else {
        // Create new attendance record
        attendanceData['dateKey'] = dateKey;
        attendanceData['createdAt'] = FieldValue.serverTimestamp();
        attendanceData['updatedAt'] = FieldValue.serverTimestamp();
        docRef = await _firestore.collection('attendance').add(attendanceData);
        debugPrint('Attendance marked for student $studentId on $dateKey');
      }

      return docRef.id;
    } on FirebaseException catch (e) {
      debugPrint(
        'FirebaseException in markAttendance: ${e.code} - ${e.message}',
      );
      throw 'Failed to mark attendance: ${e.message ?? e.code}';
    } catch (e) {
      debugPrint('Error in markAttendance: $e');
      throw 'Failed to mark attendance: ${e.toString()}';
    }
  }

  /// Get attendance records by student
  ///
  /// [studentId] - Document ID of the student
  /// [startDate] - Optional start date filter
  /// [endDate] - Optional end date filter
  /// Returns list of attendance records
  Future<List<Map<String, dynamic>>> getAttendanceByStudent(
    String studentId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      if (studentId.trim().isEmpty) {
        throw 'Student ID is required';
      }

      Query query = _firestore
          .collection('attendance')
          .where('studentId', isEqualTo: studentId.trim());

      // Add date range filters if provided
      if (startDate != null) {
        String startKey =
            '${startDate.year}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}';
        query = query.where('dateKey', isGreaterThanOrEqualTo: startKey);
      }

      if (endDate != null) {
        String endKey =
            '${endDate.year}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day.toString().padLeft(2, '0')}';
        query = query.where('dateKey', isLessThanOrEqualTo: endKey);
      }

      QuerySnapshot querySnapshot = await query
          .orderBy('dateKey', descending: true)
          .get();

      // Convert documents to list of maps
      List<Map<String, dynamic>> attendance = querySnapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();

      debugPrint(
        'Retrieved ${attendance.length} attendance records for student $studentId',
      );
      return attendance;
    } on FirebaseException catch (e) {
      debugPrint(
        'FirebaseException in getAttendanceByStudent: ${e.code} - ${e.message}',
      );
      throw 'Failed to retrieve attendance: ${e.message ?? e.code}';
    } catch (e) {
      debugPrint('Error in getAttendanceByStudent: $e');
      throw 'Failed to retrieve attendance: ${e.toString()}';
    }
  }

  // ============================================================================
  // MARKS OPERATIONS
  // ============================================================================

  /// Add marks for a student
  ///
  /// [marksData] - Map containing marks information (studentId, subject, examType, marks, etc.)
  /// Returns the marks document ID
  Future<String> addMarks(Map<String, dynamic> marksData) async {
    try {
      // Validate required fields
      if (marksData['studentId'] == null ||
          marksData['studentId'].toString().trim().isEmpty) {
        throw 'Student ID is required';
      }
      if (marksData['subject'] == null ||
          marksData['subject'].toString().trim().isEmpty) {
        throw 'Subject is required';
      }
      if (marksData['examType'] == null ||
          marksData['examType'].toString().trim().isEmpty) {
        throw 'Exam type is required';
      }
      if (marksData['marksObtained'] == null) {
        throw 'Marks obtained is required';
      }
      if (marksData['totalMarks'] == null) {
        throw 'Total marks is required';
      }

      // Validate marks
      double marksObtained = double.parse(
        marksData['marksObtained'].toString(),
      );
      double totalMarks = double.parse(marksData['totalMarks'].toString());

      if (marksObtained < 0 || totalMarks < 0) {
        throw 'Marks cannot be negative';
      }
      if (marksObtained > totalMarks) {
        throw 'Marks obtained cannot be greater than total marks';
      }

      // Calculate percentage
      marksData['percentage'] = (marksObtained / totalMarks) * 100;

      // Add timestamps
      marksData['createdAt'] = FieldValue.serverTimestamp();
      marksData['updatedAt'] = FieldValue.serverTimestamp();

      // Add marks to Firestore
      DocumentReference docRef = await _firestore
          .collection('marks')
          .add(marksData);

      debugPrint('Marks added successfully: ${docRef.id}');
      return docRef.id;
    } on FirebaseException catch (e) {
      debugPrint('FirebaseException in addMarks: ${e.code} - ${e.message}');
      throw 'Failed to add marks: ${e.message ?? e.code}';
    } catch (e) {
      debugPrint('Error in addMarks: $e');
      throw 'Failed to add marks: ${e.toString()}';
    }
  }

  /// Get marks by student
  ///
  /// [studentId] - Document ID of the student
  /// [subject] - Optional subject filter
  /// [examType] - Optional exam type filter
  /// Returns list of marks records
  Future<List<Map<String, dynamic>>> getMarksByStudent(
    String studentId, {
    String? subject,
    String? examType,
  }) async {
    try {
      if (studentId.trim().isEmpty) {
        throw 'Student ID is required';
      }

      Query query = _firestore
          .collection('marks')
          .where('studentId', isEqualTo: studentId.trim());

      // Add optional filters
      if (subject != null && subject.trim().isNotEmpty) {
        query = query.where('subject', isEqualTo: subject.trim());
      }

      if (examType != null && examType.trim().isNotEmpty) {
        query = query.where('examType', isEqualTo: examType.trim());
      }

      QuerySnapshot querySnapshot = await query
          .orderBy('createdAt', descending: true)
          .get();

      // Convert documents to list of maps
      List<Map<String, dynamic>> marks = querySnapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();

      debugPrint(
        'Retrieved ${marks.length} marks records for student $studentId',
      );
      return marks;
    } on FirebaseException catch (e) {
      debugPrint(
        'FirebaseException in getMarksByStudent: ${e.code} - ${e.message}',
      );
      throw 'Failed to retrieve marks: ${e.message ?? e.code}';
    } catch (e) {
      debugPrint('Error in getMarksByStudent: $e');
      throw 'Failed to retrieve marks: ${e.toString()}';
    }
  }

  /// Update marks
  ///
  /// [marksId] - Document ID of the marks to update
  /// [marksData] - Map containing updated marks information
  Future<void> updateMarks(
    String marksId,
    Map<String, dynamic> marksData,
  ) async {
    try {
      if (marksId.trim().isEmpty) {
        throw 'Marks ID is required';
      }

      // Recalculate percentage if marks are being updated
      if (marksData['marksObtained'] != null &&
          marksData['totalMarks'] != null) {
        double marksObtained = double.parse(
          marksData['marksObtained'].toString(),
        );
        double totalMarks = double.parse(marksData['totalMarks'].toString());

        if (marksObtained < 0 || totalMarks < 0) {
          throw 'Marks cannot be negative';
        }
        if (marksObtained > totalMarks) {
          throw 'Marks obtained cannot be greater than total marks';
        }

        marksData['percentage'] = (marksObtained / totalMarks) * 100;
      }

      // Add updated timestamp
      marksData['updatedAt'] = FieldValue.serverTimestamp();

      // Update marks document
      await _firestore.collection('marks').doc(marksId).update(marksData);

      debugPrint('Marks updated successfully: $marksId');
    } on FirebaseException catch (e) {
      debugPrint('FirebaseException in updateMarks: ${e.code} - ${e.message}');
      throw 'Failed to update marks: ${e.message ?? e.code}';
    } catch (e) {
      debugPrint('Error in updateMarks: $e');
      throw 'Failed to update marks: ${e.toString()}';
    }
  }

  /// Delete marks
  ///
  /// [marksId] - Document ID of the marks to delete
  Future<void> deleteMarks(String marksId) async {
    try {
      if (marksId.trim().isEmpty) {
        throw 'Marks ID is required';
      }

      // Delete marks document
      await _firestore.collection('marks').doc(marksId).delete();

      debugPrint('Marks deleted successfully: $marksId');
    } on FirebaseException catch (e) {
      debugPrint('FirebaseException in deleteMarks: ${e.code} - ${e.message}');
      throw 'Failed to delete marks: ${e.message ?? e.code}';
    } catch (e) {
      debugPrint('Error in deleteMarks: $e');
      throw 'Failed to delete marks: ${e.toString()}';
    }
  }
}
