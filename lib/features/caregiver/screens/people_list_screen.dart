import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/models/person_profile.dart';
import '../../../core/services/person_service.dart';
import '../../../core/providers/session_provider.dart';
import 'add_person_screen.dart';

class PeopleListScreen extends StatefulWidget {
  const PeopleListScreen({super.key});

  @override
  State<PeopleListScreen> createState() => _PeopleListScreenState();
}

class _PeopleListScreenState extends State<PeopleListScreen> {
  List<PersonProfile> _people = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPeople();
  }

  Future<void> _loadPeople() async {
    final session = context.read<SessionProvider>().session;
    if (session == null) return;

    // Use linkedPatientId for caregivers, own id for patients
    final patientId = session.isCaregiver
        ? (session.linkedPatientId ?? session.id)
        : session.id;

    setState(() => _isLoading = true);
    final people = await PersonService.getPersons(patientId);
    if (mounted) {
      setState(() {
        _people = people;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.read<SessionProvider>().session;
    final patientId = session?.isCaregiver == true
        ? (session?.linkedPatientId ?? session?.id ?? '')
        : (session?.id ?? '');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        title: Text('Known People', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
      ),
      floatingActionButton: session?.isCaregiver == true
        ? FloatingActionButton.extended(
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AddPersonScreen(patientId: patientId)),
              );
              if (result == true) _loadPeople();
            },
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.person_add_rounded),
            label: Text('Add Person', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          )
        : null,
      body: _isLoading
        ? const Center(child: CircularProgressIndicator())
        : _people.isEmpty
          ? _buildEmptyState()
          : RefreshIndicator(
              onRefresh: _loadPeople,
              child: ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: _people.length,
                itemBuilder: (ctx, i) => _PersonCard(
                  person: _people[i],
                  onDelete: () async {
                    await PersonService.deletePerson(_people[i].id!);
                    _loadPeople();
                  },
                  isCaregiver: session?.isCaregiver == true,
                ),
              ),
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.people_outline_rounded, size: 80, color: Colors.grey.shade300),
            const SizedBox(height: 20),
            Text(
              'No People Registered Yet',
              style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              'Add family members, doctors, and friends so the patient can recognize them.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _PersonCard extends StatelessWidget {
  final PersonProfile person;
  final VoidCallback onDelete;
  final bool isCaregiver;

  const _PersonCard({required this.person, required this.onDelete, required this.isCaregiver});

  Color get _relationColor {
    switch (person.relationship) {
      case 'son': case 'daughter': return AppColors.primary;
      case 'spouse': return AppColors.emergency;
      case 'doctor': case 'nurse': return AppColors.success;
      default: return AppColors.accent;
    }
  }

  IconData get _relationIcon {
    switch (person.relationship) {
      case 'son': case 'daughter': return Icons.child_care_rounded;
      case 'spouse': return Icons.favorite_rounded;
      case 'doctor': return Icons.medical_services_rounded;
      case 'nurse': return Icons.health_and_safety_rounded;
      case 'friend': return Icons.emoji_people_rounded;
      case 'sibling': return Icons.people_rounded;
      default: return Icons.person_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 15, offset: const Offset(0, 5)),
        ],
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: _relationColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(_relationIcon, color: _relationColor, size: 28),
          ),
          const SizedBox(width: 16),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  person.name,
                  style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: _relationColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        person.relationshipLabel,
                        style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: _relationColor),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      children: List.generate(5, (i) => Icon(
                        i < person.importanceLevel ? Icons.star_rounded : Icons.star_border_rounded,
                        size: 14,
                        color: i < person.importanceLevel ? AppColors.accent : Colors.grey.shade300,
                      )),
                    ),
                  ],
                ),
                if (person.notes.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    person.notes,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  'Last seen: ${person.lastSeenLabel}',
                  style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary, fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
          if (isCaregiver)
            IconButton(
              icon: Icon(Icons.delete_outline_rounded, color: Colors.grey.shade400, size: 22),
              onPressed: onDelete,
            ),
        ],
      ),
    );
  }
}
