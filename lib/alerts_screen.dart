import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({Key? key}) : super(key: key);

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  Set<String> readAlertIds = {};
  late Future<void> _loadFuture;

  final double userLat = 33.5651;
  final double userLng = 73.0169;

  @override
  void initState() {
    super.initState();
    _loadFuture = _loadReadAlerts();
  }

  Future<void> _loadReadAlerts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final readList = prefs.getStringList('read_alert_ids') ?? [];
      readAlertIds = readList.toSet();
    } catch (e) {
      debugPrint('Error loading read alerts: $e');
    }
  }

 Future<void> _saveReadAlerts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('read_alert_ids', readAlertIds.toList());
    } catch (e) {
      debugPrint('Error saving read alerts: $e');
    }
  }

  double calculateDistance(double lat1, double lng1, double lat2, double lng2) {
    const p = 0.017453292519943295;
    final a = 0.5 -
        cos((lat2 - lat1) * p) / 2 +
        cos(lat1 * p) * cos(lat2 * p) * (1 - cos((lng2 - lng1) * p)) / 2;
    return 12742 * asin(sqrt(a));
  }

 String formatDistance(double distanceKm) {
    if (distanceKm < 1) {
      return '${(distanceKm * 1000).toInt()}m away';
    } else {
      return '${distanceKm.toStringAsFixed(1)}km away';
    }
  }

  void markAsRead(String id) {
    setState(() {
      readAlertIds.add(id);
    });
    _saveReadAlerts();
  }
  void markAllAsRead(List<DocumentSnapshot> alerts) {
    setState(() {
      for (var alert in alerts) {
        readAlertIds.add(alert.id);
      }
    });
    _saveReadAlerts(); // Save to persistent storage
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All alerts marked as read')),
    );
  }
  IconData getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'theft':
        return Icons.shopping_bag;
      case 'accident':
        return Icons.car_crash;
      case 'fire':
        return Icons.local_fire_department;
      case 'harassment':
        return Icons.people;
      case 'emergency':
        return Icons.warning;
      default:
        return Icons.info;
    }
  }
  Color getSeverityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String timeAgo(Timestamp timestamp) {
    final diff = DateTime.now().difference(timestamp.toDate());
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hours ago';
    return '${diff.inDays} days ago';
  }
  Map<String, int> countByCategory(List<DocumentSnapshot> docs) {
    final Map<String, int> counts = {
      'Theft': 0,
      'Accident': 0,
      'Fire': 0,
      'Other': 0,
    };

    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>?;
      if (data == null) continue;

      final cat = data['category'] ?? 'Other';
      if (counts.containsKey(cat)) {
        counts[cat] = counts[cat]! + 1;
      } else {
        counts['Other'] = counts['Other']! + 1;
      }
    }
    return counts;
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerts',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),),
        automaticallyImplyLeading: false,
        backgroundColor: isDarkMode ? const Color(0xFF1E293B) : const Color(0xFF0C7DAE),
        foregroundColor: Colors.white,
        actions: [
          FutureBuilder<void>(
            future: _loadFuture,
            builder: (context, futureSnapshot) {
              if (futureSnapshot.connectionState != ConnectionState.done) {
                return const SizedBox();
              }

              return StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('incidents')
                    .orderBy('time', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const SizedBox();

                  final unreadCount = snapshot.data!.docs
                      .where((doc) => !readAlertIds.contains(doc.id))
                      .length;

                  if (unreadCount == 0) return const SizedBox();

                  return TextButton.icon(
                    onPressed: () => markAllAsRead(snapshot.data!.docs),
                    icon: const Icon(Icons.done_all, color: Colors.white),
                    label: const Text(
                      'Mark All',
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<void>(
        future: _loadFuture,
        builder: (context, futureSnapshot) {
          if (futureSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('incidents')
                .orderBy('time', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.notifications_off,
                        size: 80,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No alerts yet',
                        style: TextStyle(
                          fontSize: 18,
                          color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                );
              }

              final allDocs = snapshot.data!.docs;

              final unreadAlerts = allDocs.where((doc) => !readAlertIds.contains(doc.id)).toList();
              final readAlerts = allDocs.where((doc) => readAlertIds.contains(doc.id)).toList();

              final now = DateTime.now();
              final weekAgo = now.subtract(const Duration(days: 7));
              final weeklyDocs = allDocs.where((doc) {
                final timestamp = doc['time'] as Timestamp;
                return timestamp.toDate().isAfter(weekAgo);
              }).toList();

              final todayDocs = allDocs.where((doc) {
                final timestamp = doc['time'] as Timestamp;
                final docDate = timestamp.toDate();
                return docDate.year == now.year &&
                    docDate.month == now.month &&
                    docDate.day == now.day;
              }).toList();

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (unreadAlerts.isNotEmpty) ...[
                    Row(
                      children: [
                        const Icon(Icons.notifications_active, color: Colors.red),
                        const SizedBox(width: 8),
                        Text(
                          'New Alerts (${unreadAlerts.length})',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...unreadAlerts.map((doc) => _buildAlertCard(doc, false, isDarkMode)),
                    const SizedBox(height: 24),
                  ],

                  Row(
                    children: [
                      const Icon(Icons.bar_chart, color: Colors.blue),
                      const SizedBox(width: 8),
                      Text(
                        'Summaries',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.white : Colors.black,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildWeeklySummaryCard(weeklyDocs, isDarkMode),
                  const SizedBox(height: 12),
                  _buildDailySummaryCard(todayDocs, isDarkMode),
                  const SizedBox(height: 24),

                  if (readAlerts.isNotEmpty) ...[
                    Row(
                      children: [
                        Icon(Icons.history, color: isDarkMode ? Colors.grey[400] : Colors.grey),
                        const SizedBox(width: 8),
                        Text(
                          'Earlier Alerts',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDarkMode ? Colors.white : Colors.black,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...readAlerts.map((doc) => _buildAlertCard(doc, true, isDarkMode)),
                  ],
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildAlertCard(DocumentSnapshot doc, bool isRead, bool isDarkMode) {
    final data = doc.data() as Map<String, dynamic>;
    final title = data['title'] ?? data['category'] ?? 'Incident';
    final location = data['location'] ?? 'Unknown location';
    final category = data['category'] ?? 'Other';
    final severity = data['severity'] ?? 'Low';
    final timestamp = data['time'] as Timestamp;
    final lat = data['latitude'] ?? 0.0;
    final lng = data['longitude'] ?? 0.0;

    final distanceKm = calculateDistance(userLat, userLng, lat, lng);
    final distance = formatDistance(distanceKm);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: isRead ? 1 : 3,
      color: isRead ? (isDarkMode ? const Color(0xFF334155) : Colors.grey[100]) : (isDarkMode ? const Color(0xFF1E293B) : Colors.white),
      child: InkWell(
        onTap: () {
          markAsRead(doc.id);
          _showAlertDetails(data, distance, timeAgo(timestamp), isDarkMode);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: getSeverityColor(severity),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Category icon
                  Icon(
                    getCategoryIcon(category),
                    size: 24,
                    color: getSeverityColor(severity),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                        color: isDarkMode ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                if (!isRead)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'NEW',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  else
                    const Icon(Icons.check_circle, color: Colors.green, size: 20),
                ],
              ),
              const SizedBox(height: 8),

              Row(
                children: [
                  Icon(Icons.location_on, size: 16, color: isDarkMode ? Colors.grey[400] : Colors.grey),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      location,
                      style: TextStyle(fontSize: 14, color: isDarkMode ? Colors.grey[400] : Colors.grey),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),

              Text(
                '$distance • ${timeAgo(timestamp)}',
                style: TextStyle(fontSize: 12, color: isDarkMode ? Colors.grey[400] : Colors.grey),
              ),
              const SizedBox(height: 4),

              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    markAsRead(doc.id);
                    _showAlertDetails(data, distance, timeAgo(timestamp), isDarkMode);
                  },
                  child: const Text('View Details'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildWeeklySummaryCard(List<DocumentSnapshot> weeklyDocs, bool isDarkMode) {
    final total = weeklyDocs.length;
    final counts = countByCategory(weeklyDocs);

    String status;
    Color statusColor;
    if (total == 0) {
      status = 'ALL CLEAR';
      statusColor = Colors.blue;
    } else if (total < 10) {
      status = 'SAFE';
      statusColor = Colors.green;
    } else if (total < 20) {
      status = 'MODERATE';
      statusColor = Colors.orange;
    } else {
      status = 'HIGH ALERT';
      statusColor = Colors.red;
    }

    return Card(
      elevation: 2,
      color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.calendar_today, color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  'This Week',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total Incidents:', style: TextStyle(color: isDarkMode ? Colors.grey[300] : Colors.black)),
                Text(
                  '$total',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue),
                ),
              ],
            ),
            const SizedBox(height: 8),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Area Status:', style: TextStyle(color: isDarkMode ? Colors.grey[300] : Colors.black)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: statusColor, width: 1.5),
                  ),
                  child: Row(
                    children: [
                      Text(
                        status,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        status == 'ALL CLEAR' || status == 'SAFE' ? Icons.check_circle : Icons.warning,
                        color: statusColor,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),

            Text(
              'Breakdown by Category:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            _buildBreakdownRow('🛍️', 'Theft', counts['Theft']!, isDarkMode),
            _buildBreakdownRow('🚗', 'Accident', counts['Accident']!, isDarkMode),
            _buildBreakdownRow('🔥', 'Fire', counts['Fire']!, isDarkMode),
            _buildBreakdownRow('📦', 'Other', counts['Other']!, isDarkMode),
          ],
        ),
      ),
    );
  }
  Widget _buildDailySummaryCard(List<DocumentSnapshot> todayDocs, bool isDarkMode) {
    final total = todayDocs.length;

    String status;
    Color statusColor;
    if (total == 0) {
      status = 'ALL CLEAR';
      statusColor = Colors.blue;
    } else if (total < 3) {
      status = 'SAFE';
      statusColor = Colors.green;
    } else if (total < 6) {
      status = 'MODERATE';
      statusColor = Colors.orange;
    } else {
      status = 'HIGH ALERT';
      statusColor = Colors.red;
    }
    String mostActiveTime = 'No data';
    if (todayDocs.isNotEmpty) {
      Map<int, int> hourCounts = {};
      for (var doc in todayDocs) {
        final timestamp = doc['time'] as Timestamp;
        final hour = timestamp.toDate().hour;
        hourCounts[hour] = (hourCounts[hour] ?? 0) + 1;
      }

      if (hourCounts.isNotEmpty) {
        final mostActiveHour = hourCounts.entries.reduce((a, b) => a.value > b.value ? a : b).key;
        mostActiveTime = '${mostActiveHour}:00 - ${mostActiveHour + 1}:00';
      }
    }

    return Card(
      elevation: 2,
      color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.today, color: Colors.orange),
                const SizedBox(width: 8),
                Text(
                  'Today',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Incidents Today:', style: TextStyle(color: isDarkMode ? Colors.grey[300] : Colors.black)),
                Text(
                  '$total',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orange),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Your Area:', style: TextStyle(color: isDarkMode ? Colors.grey[300] : Colors.black)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: statusColor, width: 1.5),
                  ),
                  child: Row(
                    children: [
                      Text(
                        status,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        status == 'ALL CLEAR' || status == 'SAFE' ? Icons.check_circle : Icons.warning,
                        color: statusColor,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Peak Hour:', style: TextStyle(color: isDarkMode ? Colors.grey[300] : Colors.black)),
                Text(
                  mostActiveTime,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBreakdownRow(String emoji, String label, int count, bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: TextStyle(fontSize: 14, color: isDarkMode ? Colors.grey[300] : Colors.black))),
          Text('$count', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: isDarkMode ? Colors.white : Colors.black)),
        ],
      ),
    );
  }

  void _showAlertDetails(Map<String, dynamic> data, String distance, String time, bool isDarkMode) {
    final title = data['title'] ?? data['category'] ?? 'Incident';
    final category = data['category'] ?? 'Other';
    final severity = data['severity'] ?? 'Low';
    final location = data['location'] ?? 'Unknown';
    final description = data['description'] ?? 'No description';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
        title: Row(
          children: [
            Icon(getCategoryIcon(category), color: getSeverityColor(severity)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow(Icons.location_on, 'Location', location, isDarkMode),
            const SizedBox(height: 8),
            _buildDetailRow(Icons.access_time, 'Time', time, isDarkMode),
            const SizedBox(height: 8),
            _buildDetailRow(Icons.priority_high, 'Severity', severity.toUpperCase(), isDarkMode),
            const SizedBox(height: 8),
            _buildDetailRow(Icons.description, 'Description', description, isDarkMode),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value, bool isDarkMode) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: isDarkMode ? Colors.grey[400] : Colors.grey),
        const SizedBox(width: 8),
        Text('$label: ', style: TextStyle(fontWeight: FontWeight.bold, color: isDarkMode ? Colors.white : Colors.black)),
        Expanded(
          child: Text(value, style: TextStyle(color: isDarkMode ? Colors.grey[300] : Colors.black)),
        ),
      ],
    );
  }
}