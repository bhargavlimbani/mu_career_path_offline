import 'dart:convert';
import 'dart:io' show File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import '../data/local_data.dart';
import '../models/user_model.dart';
import 'student_profile_view.dart';

class StudentDashboard extends StatefulWidget {
  @override
  _StudentDashboardState createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  final LocalData ld = LocalData();

  @override
  void initState() {
    super.initState();
    ld.init().then((_) => setState(() {}));
  }

  // ✅ Universal function for loading profile photo (works on web + Android + desktop)
  ImageProvider? _buildImageProvider(String? path) {
    if (path == null || path.isEmpty) return null;

    if (kIsWeb) {
      try {
        return MemoryImage(base64Decode(path));
      } catch (_) {
        return null;
      }
    } else {
      final file = File(path);
      if (file.existsSync()) return FileImage(file);
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ld.currentUser;
    final allStudents = ld.users.where((u) => u.role == UserRole.student).toList();
    final myExperiences = ld.experiences
        .where((e) => e.studentId == user?.id)
        .toList();

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text('Student Dashboard')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Student Dashboard'),
        actions: [
          IconButton(
            icon: Icon(Icons.exit_to_app),
            onPressed: () async {
              await ld.logout();
              Navigator.pushReplacementNamed(context, '/');
            },
          )
        ],
      ),
      
      // Admin Contact Information
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Admin Contacts',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Training & Placement Cell',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            ...ld.users
                .where((user) => user.role == UserRole.admin)
                .map((admin) => ListTile(
                      leading: CircleAvatar(
                        child: Icon(Icons.admin_panel_settings),
                      ),
                      title: Text(admin.email),
                      subtitle: Text('Training & Placement Officer'),
                    ))
                .toList(),
          ],
        ),
      ),
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            // Profile Section
            Card(
              margin: EdgeInsets.all(12),
              child: ListTile(
                leading: CircleAvatar(
                  radius: 28,
                  backgroundImage: _buildImageProvider(user.photoPath),
                  child: user.photoPath == null
                      ? Icon(Icons.person, size: 28)
                      : null,
                ),
                title: Text(user.name),
                subtitle: Text('${user.email}\n${user.branch} • Year ${user.year}'),
                isThreeLine: true,
                trailing: ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, '/edit_profile')
                      .then((_) async {
                    await ld.init();
                    setState(() {});
                  }),
                  child: Text('Edit'),
                ),
              ),
            ),
            
            // Action Buttons
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: Icon(Icons.add),
                      label: Text('Add Experience'),
                      onPressed: () => Navigator.pushNamed(context, '/add_experience')
                          .then((_) async {
                        await ld.init();
                        setState(() {});
                      }),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: Icon(Icons.business),
                      label: Text('Companies'),
                      onPressed: () => Navigator.pushNamed(context, '/companies'),
                    ),
                  ),
                ],
              ),
            ),
            
            SizedBox(height: 16),
            
            // Tab Bar
            TabBar(
              tabs: [
                Tab(text: 'My Profile'),
                Tab(text: 'All Students (${allStudents.length})'),
              ],
            ),
            
            // Tab Content
            Expanded(
              child: TabBarView(
                 children: [
                   // My Profile Tab
                   _buildMyProfileTab(user, myExperiences),
                   
                   // All Students Tab
                   _buildAllStudentsTab(allStudents),
                 ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMyProfileTab(UserModel user, List<dynamic> myExperiences) {
    return Padding(
      padding: EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // My Experiences Section
          Text('My Placement Experiences',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Expanded(
            child: myExperiences.isEmpty
                ? Center(child: Text('No experiences submitted yet.'))
                : ListView.builder(
                    itemCount: myExperiences.length,
                    itemBuilder: (context, i) {
                      var e = myExperiences[i];
                      return Card(
                        margin: EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          title: Text('${e.companyName} — ${e.role}'),
                          subtitle: Text(
                            'Package: ${e.package}\n${e.tips}',
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                          isThreeLine: true,
                          trailing: e.approved
                              ? Icon(Icons.check_circle, color: Colors.green)
                              : Text('Pending',
                                  style: TextStyle(color: Colors.orange)),
                        ),
                      );
                    },
                  ),
          ),

          // Resume List
          SizedBox(height: 16),
          Text('My Resume History',
              style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 6),

          if (user.resumePaths.isEmpty)
            Text('No resumes uploaded.')
          else
            ...user.resumePaths.reversed.map(
              (p) {
                final file = File(p);
                final exists = !kIsWeb && file.existsSync();
                return Card(
                  child: ListTile(
                    leading: Icon(Icons.picture_as_pdf, color: Colors.red),
                    title: Text(p.split('/').last),
                    subtitle: Text(exists ? 'Stored locally' : p),
                    trailing: IconButton(
                      icon: Icon(Icons.open_in_new, color: Colors.blue),
                      onPressed: () async {
                        if (kIsWeb) {
                          showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: Text('Resume Information'),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('File: ${p.split('/').last}'),
                                  SizedBox(height: 8),
                                  Text('Note: PDF viewing is not available on web. Download the file to view it.'),
                                ],
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text('OK'),
                                ),
                              ],
                            ),
                          );
                        } else if (exists) {
                          try {
                            await OpenFilex.open(p);
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Could not open file: $e')),
                            );
                          }
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('File not found. Please re-upload your resume.'),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildAllStudentsTab(List<UserModel> students) {
    if (students.isEmpty) {
      return Center(child: Text('No students registered yet.'));
    }

    return ListView.builder(
      padding: EdgeInsets.all(12),
      itemCount: students.length,
      itemBuilder: (context, index) {
        final student = students[index];
        final studentExperiences = ld.experiences.where((e) => e.studentId == student.id).toList();
        final approvedCount = studentExperiences.where((e) => e.approved).length;
        final pendingCount = studentExperiences.where((e) => !e.approved).length;

        return Card(
          margin: EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => StudentProfileView(student: student),
                ),
              );
            },
            leading: CircleAvatar(
              radius: 30,
              backgroundImage: _buildImageProvider(student.photoPath),
              child: student.photoPath == null
                  ? Text(
                      student.name.isNotEmpty ? student.name[0].toUpperCase() : 'S',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    )
                  : null,
            ),
            title: Text(student.name),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${student.email}'),
                Text('${student.branch} • Year ${student.year}'),
                if (studentExperiences.isNotEmpty)
                  Text(
                    'Experiences: $approvedCount approved, $pendingCount pending',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                if (student.resumePaths.isNotEmpty)
                  Text(
                    'Resumes: ${student.resumePaths.length} uploaded',
                    style: TextStyle(fontSize: 12, color: Colors.blue[600]),
                  ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (student.resumePaths.isNotEmpty)
                  Icon(Icons.picture_as_pdf, color: Colors.red, size: 20),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward_ios, size: 16),
              ],
            ),
            isThreeLine: true,
          ),
        );
      },
    );
  }
}
