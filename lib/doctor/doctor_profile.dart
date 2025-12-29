import 'package:doctorapp/auth/login_page.dart';
import 'package:doctorapp/doctor/model/booking.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class DoctorProfile extends StatefulWidget {
  const DoctorProfile({super.key});

  @override
  State<DoctorProfile> createState() => _DoctorProfileState();
}

class _DoctorProfileState extends State<DoctorProfile> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _database = FirebaseDatabase.instance.ref();

  List<Booking> _bookings = [];
  bool _isLoading = true;

  String firstName = "Loading...";
  String lastName = "";
  String city = "";
  String phoneNumber = "";

  @override
  void initState() {
    super.initState();
    _fetchDoctorData(); // استدعاء دالة البيانات
    _fetchBookings(); // استدعاء دالة المواعيد
  }

  Future<void> _fetchDoctorData() async {
    String? currentUserId = _auth.currentUser?.uid;
    if (currentUserId != null) {
      // التعديل هنا: المسار هو 'Doctors' كما في الصورة الخاصة بك
      DataSnapshot snapshot = await _database
          .child('Doctors')
          .child(currentUserId)
          .get();

      if (snapshot.exists) {
        Map<dynamic, dynamic> data = snapshot.value as Map<dynamic, dynamic>;
        setState(() {
          firstName = data['firstName'] ?? "No Name";
          lastName = data['lastName'] ?? "";
          city = data['city'] ?? "No City";
          phoneNumber = data['phoneNumber'] ?? "No Phone";
        });
      }
    }
  }

  Future<void> _fetchBookings() async {
    String? currentUserId = _auth.currentUser?.uid;
    if (currentUserId != null) {
      await _database
          .child('Requests')
          .orderByChild('receiver')
          .equalTo(currentUserId)
          .once()
          .then((DatabaseEvent event) {
            if (event.snapshot.value != null) {
              Map<dynamic, dynamic> bookingMap =
                  event.snapshot.value as Map<dynamic, dynamic>;
              List<Booking> tempBookings = [];
              bookingMap.forEach((key, value) {
                tempBookings.add(
                  Booking.fromMap(Map<String, dynamic>.from(value)),
                );
              });
              setState(() {
                _bookings = tempBookings;
                _isLoading = false;
              });
            } else {
              setState(() {
                _isLoading = false;
              });
            }
          });
    }
  }

  void _logout() async {
    await _auth.signOut();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text("Profile", style: TextStyle(color: Colors.black)),
        actions: [
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout, color: Colors.blue),
          ),
        ],
      ),
      body: Column(
        children: [
          // كارت البيانات العلوية
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F0F9),
              borderRadius: BorderRadius.circular(25),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, size: 40),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "$firstName $lastName",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        _auth.currentUser?.email ?? "",
                        style: const TextStyle(color: Colors.black54),
                      ),
                      Text(
                        "$city - $phoneNumber",
                        style: const TextStyle(color: Colors.black54),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 25, vertical: 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "All Appointment",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _bookings.isEmpty
                ? const Center(child: Text('No booking available'))
                : ListView.builder(
                    itemCount: _bookings.length,
                    itemBuilder: (context, index) {
                      final booking = _bookings[index];
                      return _buildBookingItem(booking);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingItem(Booking booking) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F0F9),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                booking.description,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                "${booking.date} | ${booking.time}",
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          _buildStatusLabel(booking.status),
        ],
      ),
    );
  }

  Widget _buildStatusLabel(String status) {
    Color color = Colors.blue;
    if (status == "Completed") color = Colors.green;
    if (status == "Accepted") color = Colors.orange;
    if (status == "Rejected") color = Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        status,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }
}
