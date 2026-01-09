import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:hive/hive.dart';
class EmergencyContactsScreen extends StatefulWidget {
  const EmergencyContactsScreen({super.key});

  @override
  State<EmergencyContactsScreen> createState() =>
      _EmergencyContactsScreenState();
}

class _EmergencyContactsScreenState extends State<EmergencyContactsScreen> {
  final Color primaryBlue = const Color(0xFF0C7DAE);
  Box? _box;

  List<Map<String, String>> personalContacts = [];

  @override
  void initState() {
    super.initState();
    _initBox();
  }

  Future<void> _initBox() async {
    _box = await Hive.openBox('emergencyContacts');
    _loadContacts();
  }

  void _loadContacts() {
    if (_box == null) return;

    final saved = _box!.get('contacts');
    if (saved != null && saved is List) {
      setState(() {
        personalContacts = List<Map<String, String>>.from(
          saved.map((e) => Map<String, String>.from(e)),
        );
      });
    }
  }

  void _saveContacts() {
    _box?.put('contacts', personalContacts);
  }

  Future<void> _makeCall(String number) async {
    final cleanNumber = number.replaceAll(RegExp(r'[^0-9+]'), '');
    final Uri uri = Uri(scheme: 'tel', path: cleanNumber);

    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Cannot open dialer for $cleanNumber')),
        );
      }
    }
  }

  void _showAddContactDialog() {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final relationController = TextEditingController();

    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Add Emergency Contact',
            style: TextStyle(color: isDarkMode ? Colors.white : Colors.black)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
              decoration: InputDecoration(
                labelText: 'Name',
                prefixIcon: Icon(Icons.person,
                    color: isDarkMode ? Colors.white : Colors.black54),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
              decoration: InputDecoration(
                labelText: 'Phone Number',
                prefixIcon: Icon(Icons.phone,
                    color: isDarkMode ? Colors.white : Colors.black54),
                border: const OutlineInputBorder(),
                hintText: '+92 300 1234567',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: relationController,
              style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
              decoration: InputDecoration(
                labelText: 'Relationship',
                prefixIcon: Icon(Icons.people,
                    color: isDarkMode ? Colors.white : Colors.black54),
                border: const OutlineInputBorder(),
                hintText: 'e.g., Father, Friend',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style:
                TextStyle(color: isDarkMode ? Colors.white : Colors.black)),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty &&
                  phoneController.text.isNotEmpty) {
                setState(() {
                  personalContacts.add({
                    'name': nameController.text,
                    'phone': phoneController.text,
                    'relation': relationController.text,
                  });
                });
                _saveContacts();
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Contact added successfully')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryBlue,
            ),
            child: const Text('Add',style: TextStyle(color: Colors.white),),
          ),
        ],
      ),
    );
  }

  void _showEditContactDialog(int index) {
    final contact = personalContacts[index];
    final nameController = TextEditingController(text: contact['name']);
    final phoneController = TextEditingController(text: contact['phone']);
    final relationController = TextEditingController(text: contact['relation']);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Edit Contact',
            style: TextStyle(color: isDarkMode ? Colors.white : Colors.black)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
              decoration: InputDecoration(
                labelText: 'Name',
                prefixIcon: Icon(Icons.person,
                    color: isDarkMode ? Colors.white : Colors.black54),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
              decoration: InputDecoration(
                labelText: 'Phone Number',
                prefixIcon: Icon(Icons.phone,
                    color: isDarkMode ? Colors.white : Colors.black54),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: relationController,
              style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
              decoration: InputDecoration(
                labelText: 'Relationship',
                prefixIcon: Icon(Icons.people,
                    color: isDarkMode ? Colors.white : Colors.black54),
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style:
                TextStyle(color: isDarkMode ? Colors.white : Colors.black)),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                personalContacts[index] = {
                  'name': nameController.text,
                  'phone': phoneController.text,
                  'relation': relationController.text,
                };
              });
              _saveContacts();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Contact updated')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: primaryBlue),
            child: const Text('Update',style: TextStyle(color: Colors.white),),
          ),
        ],
      ),
    );
  }

  void _deleteContact(int index) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete Contact',
            style: TextStyle(color: isDarkMode ? Colors.white : Colors.black)),
        content: Text('Are you sure you want to delete this contact?',
            style: TextStyle(color: isDarkMode ? Colors.white : Colors.black)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style:
                TextStyle(color: isDarkMode ? Colors.white : Colors.black)),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                personalContacts.removeAt(index);
              });
              _saveContacts();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Contact deleted')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showContactOptions(int index) {
    final contact = personalContacts[index];
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(contact['name']!,
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black)),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.phone, color: Colors.green),
              title: Text('Call',
                  style:
                  TextStyle(color: isDarkMode ? Colors.white : Colors.black)),
              onTap: () {
                Navigator.pop(context);
                _makeCall(contact['phone']!);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit, color: Colors.orange),
              title: Text('Edit',
                  style:
                  TextStyle(color: isDarkMode ? Colors.white : Colors.black)),
              onTap: () {
                Navigator.pop(context);
                _showEditContactDialog(index);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: Text('Delete',
                  style:
                  TextStyle(color: isDarkMode ? Colors.white : Colors.black)),
              onTap: () {
                Navigator.pop(context);
                _deleteContact(index);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor =
    isDarkMode ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);
    final cardColor = isDarkMode ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDarkMode ? Colors.white : Colors.black;
    final subtitleColor = isDarkMode ? Colors.grey[300] : Colors.grey[700];

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1E293B)
            : const Color(0xFF0C7DAE),
        foregroundColor: Colors.white,
        title: const Text(
          'Emergency Contacts',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddContactDialog,
            tooltip: 'Add Contact',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSection(
            title: '🚨 EMERGENCY SERVICES',
            cardColor: cardColor,
            textColor: subtitleColor!,
            child: Column(
              children: [
                _buildServiceTile('Police', '15', Icons.local_police, Colors.blue,
                    'Call Police', isDarkMode),
                const Divider(height: 1),
                _buildServiceTile(
                    'Rescue 1122', '1122', Icons.medical_services, Colors.red,
                    'Call Rescue', isDarkMode),
                const Divider(height: 1),
                _buildServiceTile(
                    'Fire Brigade', '16', Icons.fire_truck, Colors.orange,
                    'Call Fire Department', isDarkMode),
                const Divider(height: 1),
                _buildServiceTile('Emergency Helpline', '115', Icons.emergency,
                    Colors.green, 'Call Emergency', isDarkMode),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _buildSection(
            title: '👥 MY EMERGENCY CONTACTS',
            cardColor: cardColor,
            textColor: subtitleColor,
            child: personalContacts.isEmpty
                ? SizedBox(
              height: MediaQuery.of(context).size.height * 0.5,
              child: Center(
                child: GestureDetector(
                  onTap: _showAddContactDialog,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.person_add_alt_1,
                          size: 64, color: subtitleColor),
                      const SizedBox(height: 16),
                      Text('No contacts added yet',
                          style: TextStyle(
                              fontSize: 16, color: subtitleColor)),
                      const SizedBox(height: 8),
                      Text('Tap + to add emergency contacts',
                          style: TextStyle(
                              fontSize: 14, color: subtitleColor)),
                    ],
                  ),
                ),
              ),
            )
                : Column(
              children: List.generate(personalContacts.length, (index) {
                final contact = personalContacts[index];
                return Column(
                  children: [
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: primaryBlue.withOpacity(0.1),
                        child: Text(
                          contact['name']![0].toUpperCase(),
                          style: TextStyle(
                              color: primaryBlue,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                      title: Text(contact['name']!,
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: textColor)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(contact['phone']!,
                              style: TextStyle(color: subtitleColor)),
                          if (contact['relation']!.isNotEmpty)
                            Text(contact['relation']!,
                                style: TextStyle(
                                    fontSize: 12,
                                    color: subtitleColor)),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                              icon: const Icon(Icons.phone,
                                  color: Colors.green),
                              onPressed: () =>
                                  _makeCall(contact['phone']!)),
                          IconButton(
                              icon: Icon(Icons.more_vert,
                                  color: subtitleColor),
                              onPressed: () =>
                                  _showContactOptions(index)),
                        ],
                      ),
                    ),
                    if (index < personalContacts.length - 1)
                      const Divider(height: 1),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
      {required String title,
        required Widget child,
        required Color cardColor,
        required Color textColor}) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(title,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                    letterSpacing: 0.5)),
          ),
          child,
        ],
      ),
    );
  }

  Widget _buildServiceTile(String name, String number, IconData icon, Color color,
      String tooltip, bool isDarkMode) {
    final textColor = isDarkMode ? Colors.white : Colors.black87;
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, color: color, size: 24),
      ),
      title: Text(name,
          style: TextStyle(fontWeight: FontWeight.w600, color: textColor)),
      subtitle: Text(number, style: TextStyle(color: textColor)),
      trailing: ElevatedButton(
        onPressed: () => _makeCall(number),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [Icon(Icons.phone, size: 18), SizedBox(width: 4), Text('Call')],
        ),
      ),
    );
  }
}
