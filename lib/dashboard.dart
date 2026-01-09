import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:smart_community_marks/alerts_screen.dart';
import 'package:smart_community_marks/community_chat_screen.dart';
import 'package:smart_community_marks/emergency_contacts_screen.dart';
import 'package:smart_community_marks/incident_list.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smart_community_marks/incidentsdetail.dart';
import 'package:smart_community_marks/report_incident_screen.dart';
import 'package:smart_community_marks/profile.dart';
import 'package:smart_community_marks/sos_screen.dart';
import 'map.dart';


class DashboardScreen extends StatefulWidget {
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int myIndex = 0;

  List<Widget> widgetList = [
    Dashboard(),
    SafetyMapScreen(),
    ReportIncidentScreen(),
    AlertsScreen(),
    ProfileScreen()
  ];

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widgetList[myIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF0C7DAE),
        unselectedItemColor:
        Theme.of(context).brightness == Brightness.dark
            ? Colors.grey[400]
            : Colors.grey[600],
        backgroundColor:
        Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1E293B)
            : Colors.white,
        currentIndex: myIndex,
        onTap: (index) {
          setState(() {
            myIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.map), label: "Map"),
          BottomNavigationBarItem(icon: Icon(Icons.add), label: "Report"),
          BottomNavigationBarItem(icon: Icon(Icons.add_alert_rounded), label: "Alert"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}



class Dashboard extends StatefulWidget {
  @override
  State<Dashboard> createState() => _DashboardState();

  static String timeAgo(Timestamp timestamp) {
    final diff = DateTime.now().difference(timestamp.toDate());
    if (diff.inMinutes < 60) return "${diff.inMinutes} min ago";
    if (diff.inHours < 24) return "${diff.inHours} hours ago";
    return "${diff.inDays} days ago";
  }
}

class _DashboardState extends State<Dashboard> {
  @override

  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return  Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1E293B)
            : const Color(0xFF0C7DAE),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: Text(
          'Dashboard',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),


      ),
      body: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: SingleChildScrollView(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
                color: isDarkMode ? const Color(0xFF0F172A) : const Color(0xFFF5F7FA)
            ),
            child: Padding(
              padding: const EdgeInsets.only(left: 20, right: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Container(
                          height: 120,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(context, MaterialPageRoute(builder: (context)=>IncidentsScreen()));
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.report_outlined,
                                  size: 32,
                                  color: Color(0xFF0C7DAE),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  "View\nIncident",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: isDarkMode ? Colors.white : Colors.black87,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          height: 120,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => EmergencyContactsScreen(),
                                ),
                              );
                              },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.call,
                                  size: 30,
                                  color:Color(0xFF0C7DAE),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  "SOS\nCall",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: isDarkMode ? Colors.white : Colors.black87,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          height: 120,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(context, MaterialPageRoute(builder: (context)=>CommunityChatScreen()));
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                FaIcon(FontAwesomeIcons.comments,size: 28,
                                  color: Color(0xFF0C7DAE),),
                                SizedBox(height: 9),
                                Text(
                                  "Group\nChat",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: isDarkMode ? Colors.white : Colors.black87,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  Padding(
                    padding: const EdgeInsets.only(top: 20, bottom: 20),
                    child: Container(
                      width: double.infinity,
                      height: 140,
                      decoration: BoxDecoration(
                        color: Color(0xFFDC2626),
                        borderRadius: BorderRadius.circular(13),
                        boxShadow: [
                          BoxShadow(blurRadius: 10, color: Color(0x55D32F2F)),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context)=>SosScreen()));
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFFE33131),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 8,
                          shadowColor: Color(0xFFDC2626),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              size: 50,
                              color: Colors.white,
                            ),
                            SizedBox(width: 20),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "SOS EMERGENCY",
                                  style: TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  "Tap for immediate help",
                                  style: TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Latest Incidents",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: isDarkMode ? Colors.white : Colors.black,
                        ),
                      ),
                      TextButton(
                          onPressed: () {},
                          child:Row(
                            children: [
                              TextButton(
                                onPressed: (){
                                  Navigator.push(context, MaterialPageRoute(builder: (context)=>IncidentsScreen()));
                                },
                                child: Text("See All",
                                    style: TextStyle(fontSize: 15, color: isDarkMode ? Colors.grey[300] : Colors.black87)),
                              ),
                              Icon(Icons.keyboard_arrow_right_outlined,color: isDarkMode ? Colors.grey[400] : Colors.grey,),
                            ],
                          )
                      ),
                    ],
                  ),
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('incidents')
                        .orderBy('time', descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: snapshot.data!.docs.length > 3 ? 3 : snapshot.data!.docs.length,
                        itemBuilder: (context, index) {
                          final data = snapshot.data!.docs[index];
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>IncidentDetailsScreen(doc: data),
                                ),
                              );
                            },
                            child: Card(
                              color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 4,
                                    height: 80,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFE33131),
                                      borderRadius: BorderRadius.only(
                                        topLeft: Radius.circular(12),
                                        bottomLeft: Radius.circular(12),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: ListTile(
                                      leading: Container(
                                        height: 50,
                                        width: 50,
                                        decoration: BoxDecoration(
                                          color: isDarkMode
                                              ? const Color(0xFF334155)
                                              : const Color(0xFFF8F5F5),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: const Icon(
                                          Icons.warning,
                                          color: Color(0xFFE33131),
                                        ),
                                      ),
                                      title: Text(
                                        data.data().toString().contains('title')
                                            ? data['title']
                                            : 'No title',
                                        style: TextStyle(
                                          color: isDarkMode ? Colors.white : Colors.black,
                                        ),
                                      ),
                                      subtitle: Text(
                                        Dashboard.timeAgo(data['time']),
                                        style: TextStyle(
                                          color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );


                        },
                      );
                    },
                  ),
                  SizedBox(height: 5,),
                  Container(
                    height: 220,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                            color: isDarkMode ? Colors.black.withOpacity(0.3) : Colors.black12,
                            blurRadius: 5
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Weekly Trends",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDarkMode ? Colors.white : Colors.black,
                          ),
                        ),
                        SizedBox(height: 10),
                        Expanded(
                          child: StreamBuilder<QuerySnapshot>(
                            stream: FirebaseFirestore.instance
                                .collection('incidents')
                                .snapshots(),
                            builder: (context, snapshot) {
                              if (!snapshot.hasData) {
                                return const Center(child: CircularProgressIndicator());
                              }

                              final counts = _countByCategory(snapshot.data!.docs);
                              final max = counts.values.reduce((a, b) => a > b ? a : b);

                              double maxBarHeight = 65;
                              double minBarHeight = 10;

                              double barHeight(int value) {
                                if (max == 0) return minBarHeight;
                                final h = (value / max) * maxBarHeight;
                                return h < minBarHeight ? minBarHeight : h;
                              }

                              return Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  _bar("Theft", barHeight(counts['Theft']!), const Color(0xFFDC2626), isDarkMode),
                                  _bar("Accident", barHeight(counts['Accident']!), const Color(0xFFF59E0B), isDarkMode),
                                  _bar("Fire", barHeight(counts['Fire']!), const Color(0xFF0C7DAE), isDarkMode),
                                  _bar("Other", barHeight(counts['Other']!), const Color(0xFF10B981), isDarkMode),
                                ],
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
Widget _bar(String label, double height, Color color, bool isDarkMode) {
  return SizedBox(
      height: 120,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            width: 28,
            height: height,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
            ),
          ),
          SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: isDarkMode ? Colors.white : Colors.black,
            ),
          ),
        ],
      )
  );
}
Map<String, int> _countByCategory(List<QueryDocumentSnapshot> docs) {
  final Map<String, int> counts = {
    'Theft': 0,
    'Accident': 0,
    'Fire': 0,
    'Other': 0,
  };

  for (var doc in docs) {
    final cat = doc['category'] ?? 'Other';
    if (counts.containsKey(cat)) {
      counts[cat] = counts[cat]! + 1;
    } else {
      counts['Other'] = counts['Other']! + 1;
    }
  }
  return counts;
}