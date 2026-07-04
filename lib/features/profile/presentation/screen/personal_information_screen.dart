import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../../core/theme/appcolors.dart';

class PersonalInformationScreen extends StatefulWidget {
  const PersonalInformationScreen({super.key});

  @override
  State<PersonalInformationScreen> createState() => _PersonalInformationScreenState();
}

class _PersonalInformationScreenState extends State<PersonalInformationScreen> {
  final _supabase = Supabase.instance.client;

  Map<String, dynamic>? _profile;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  // ---------- Fetch ----------
  Future<void> _fetchProfile() async {
    setState(() => _isLoading = true);

    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final response = await _supabase.from('profiles').select().eq('id', userId).single();
      if (!mounted) return;
      setState(() {
        _profile = response;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load profile: $e")),
      );
    }
  }

  // ---------- Update (single or multiple columns at once) ----------
  Future<void> _updateFields(Map<String, dynamic> fieldsToUpdate) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;

    setState(() => _isSaving = true);

    try {
      await _supabase.from('profiles').update(fieldsToUpdate).eq('id', userId);
      await _fetchProfile(); // refresh local state so the UI reflects the save immediately
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Update failed: $e")),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // ---------- Generic text edit dialog ----------
  void _showTextEditDialog(String label, String columnKey, String currentValue) {
    final controller = TextEditingController(text: currentValue == "Not set" ? "" : currentValue);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Edit $label"),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(hintText: "Enter $label"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _updateFields({columnKey: controller.text.trim()});
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  // ---------- Dropdown edit dialog — for enum-backed columns ----------
  void _showDropdownEditDialog(
      String label,
      String columnKey,
      String? currentValue,
      List<String> options,
      ) {
    String? selected = currentValue;
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text("Edit $label"),
          content: DropdownButton<String>(
            value: selected,
            isExpanded: true,
            items: options
                .map((opt) => DropdownMenuItem(value: opt, child: Text(opt)))
                .toList(),
            onChanged: (val) => setDialogState(() => selected = val),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: selected == null
                  ? null
                  : () {
                Navigator.pop(context);
                _updateFields({columnKey: selected});
              },
              child: const Text("Save"),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Birthday — date picker, not free text ----------
  Future<void> _showBirthdayPicker() async {
    final currentBirthday = _profile?['birthday'] != null
        ? DateTime.parse(_profile!['birthday'])
        : DateTime(2000, 1, 1);

    final picked = await showDatePicker(
      context: context,
      initialDate: currentBirthday,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      // Stored as a `date` column — send just the date portion
      _updateFields({'birthday': picked.toIso8601String().split('T').first});
    }
  }

  // ---------- Personality — 4 columns edited together in one dialog ----------
  void _showPersonalityEditDialog() {
    String? ei = _profile?['personality_ei'];
    String? sn = _profile?['personality_sn'];
    String? ft = _profile?['personality_ft'];
    String? pj = _profile?['personality_pj'];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text("Edit Personality Type"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _personalityDropdown("I / E", ei, ['I', 'E'], (v) => setDialogState(() => ei = v)),
              _personalityDropdown("S / N", sn, ['S', 'N'], (v) => setDialogState(() => sn = v)),
              _personalityDropdown("F / T", ft, ['F', 'T'], (v) => setDialogState(() => ft = v)),
              _personalityDropdown("P / J", pj, ['P', 'J'], (v) => setDialogState(() => pj = v)),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _updateFields({
                  'personality_ei': ei,
                  'personality_sn': sn,
                  'personality_ft': ft,
                  'personality_pj': pj,
                });
              },
              child: const Text("Save"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _personalityDropdown(
      String label,
      String? value,
      List<String> options,
      ValueChanged<String?> onChanged,
      ) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        children: [
          SizedBox(width: 60.w, child: Text(label)),
          Expanded(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              hint: const Text("Select"),
              items: options.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Formatting helpers ----------
  String _displayValue(String? key) {
    final value = _profile?[key];
    if (value == null || (value is String && value.isEmpty)) return "Not set";
    return value.toString();
  }

  String _displayBirthday() {
    final raw = _profile?['birthday'];
    if (raw == null) return "Not set";
    return DateFormat('MMMM d, y').format(DateTime.parse(raw));
  }

  String _displayPersonality() {
    final ei = _profile?['personality_ei'];
    final sn = _profile?['personality_sn'];
    final ft = _profile?['personality_ft'];
    final pj = _profile?['personality_pj'];
    if (ei == null && sn == null && ft == null && pj == null) return "Not set";
    return "${ei ?? '_'}${sn ?? '_'}${ft ?? '_'}${pj ?? '_'}";
  }

  String _displayEducation() {
    // Matches the education_level_type enum values from the schema
    final raw = _profile?['highest_education'];
    if (raw == null) return "Not set";
    const labels = {
      'high_school': 'High School',
      'bachelors': "Bachelor's",
      'masters': "Master's",
      'phd': 'PhD',
      'other': 'Other',
    };
    return labels[raw] ?? raw;
  }

  String _displayRelationshipStatus() {
    final raw = _profile?['relationship_status'];
    if (raw == null) return "Not set";
    const labels = {
      'single': 'Single',
      'in_relationship': 'In a Relationship',
      'married': 'Married',
      'divorced': 'Divorced',
      'complicated': "It's Complicated",
    };
    return labels[raw] ?? raw;
  }

  String _displayGender() {
    final raw = _profile?['gender'];
    if (raw == null) return "Not set";
    const labels = {
      'male': 'Male',
      'female': 'Female',
      'non_binary': 'Non-binary',
      'other': 'Other',
    };
    return labels[raw] ?? raw;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textDark, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Personal Information",
          style: TextStyle(color: AppColors.textDark, fontSize: 18.sp, fontWeight: FontWeight.bold),
        ),
      ),
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader("BASIC INFORMATION"),
                  _buildContainerWrapper([
                    _buildEditableRow(
                      "Username",
                      _displayValue('username'),
                      onTap: () => _showTextEditDialog("Username", 'username', _displayValue('username')),
                    ),
                    _buildEditableRow(
                      "Birthday",
                      _displayBirthday(),
                      onTap: _showBirthdayPicker,
                    ),
                    _buildEditableRow(
                      "Email Address",
                      _displayValue('email'),
                      // Email intentionally NOT editable here — changing it
                      // needs to go through Supabase's own re-verification
                      // flow (auth.updateUser), not a plain profiles UPDATE.
                      onTap: null,
                    ),
                    _buildEditableRow(
                      "Ethnicity",
                      _displayValue('ethnicity'),
                      onTap: () => _showTextEditDialog("Ethnicity", 'ethnicity', _displayValue('ethnicity')),
                    ),
                    _buildEditableRow(
                      "Gender",
                      _displayGender(),
                      onTap: () => _showDropdownEditDialog(
                        "Gender",
                        'gender',
                        _profile?['gender'],
                        ['male', 'female', 'non_binary', 'other'],
                      ),
                      isLast: true,
                    ),
                  ]),
                  SizedBox(height: 24.h),

                  _buildSectionHeader("PERSONAL INFORMATION"),
                  _buildContainerWrapper([
                    _buildEditableRow(
                      "Personality Type",
                      _displayPersonality(),
                      onTap: _showPersonalityEditDialog,
                    ),
                    _buildEditableRow(
                      "Relationship Status",
                      _displayRelationshipStatus(),
                      onTap: () => _showDropdownEditDialog(
                        "Relationship Status",
                        'relationship_status',
                        _profile?['relationship_status'],
                        ['single', 'in_relationship', 'married', 'divorced', 'complicated'],
                      ),
                    ),
                    _buildEditableRow(
                      "Education Level",
                      _displayEducation(),
                      onTap: () => _showDropdownEditDialog(
                        "Education Level",
                        'highest_education',
                        _profile?['highest_education'],
                        ['high_school', 'bachelors', 'masters', 'phd', 'other'],
                      ),
                      isLast: true,
                    ),
                  ]),
                  SizedBox(height: 24.h),
                ],
              ),
            ),
          ),
          if (_isSaving)
            Container(
              color: Colors.black.withOpacity(0.1),
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.only(left: 4.w, bottom: 8.h),
      child: Text(
        title,
        style: TextStyle(color: Colors.black38, fontSize: 11.sp, fontWeight: FontWeight.bold, letterSpacing: 0.5),
      ),
    );
  }

  Widget _buildContainerWrapper(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildEditableRow(
      String label,
      String value, {
        required VoidCallback? onTap,
        bool isLast = false,
      }) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: Text(
                    label,
                    style: TextStyle(color: AppColors.textDark, fontSize: 15.sp, fontWeight: FontWeight.w500),
                  ),
                ),
                Expanded(
                  flex: 6,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text(
                          value,
                          textAlign: TextAlign.end,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.black38, fontSize: 14.sp, fontWeight: FontWeight.w400),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      if (onTap != null)
                        Icon(Icons.arrow_forward_ios, color: Colors.black26, size: 14.r),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (!isLast)
          Divider(height: 1.h, indent: 16.w, endIndent: 16.w, color: const Color(0xFFF0F0F0)),
      ],
    );
  }
}