import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/models/person_profile.dart';
import '../../../core/services/person_service.dart';
import '../../../core/providers/session_provider.dart';
import '../widgets/add_person_dialog.dart';

class PeopleManagementScreen extends StatefulWidget {
  const PeopleManagementScreen({super.key});

  @override
  State<PeopleManagementScreen> createState() => _PeopleManagementScreenState();
}

class _PeopleManagementScreenState extends State<PeopleManagementScreen> {
  List<PersonProfile> _persons = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchPersons();
  }

  Future<void> _fetchPersons() async {
    final patientId = context.read<SessionProvider>().session?.linkedPatientId;
    if (patientId == null) return;

    setState(() => _isLoading = true);
    final persons = await PersonService.getPersons(patientId);
    setState(() {
      _persons = persons;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Social Safe Circle', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () => _showAddPersonDialog(),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _persons.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _fetchPersons,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: _persons.length,
                    itemBuilder: (context, index) => _PersonCard(
                      person: _persons[index],
                      onRefresh: _fetchPersons,
                    ),
                  ),
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline_rounded, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'No people registered yet',
            style: GoogleFonts.poppins(fontSize: 18, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'Add family and friends to help the patient recognize them.',
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[400]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _showAddPersonDialog,
            icon: const Icon(Icons.add),
            label: const Text('Add First Person'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddPersonDialog() {
    showDialog(
      context: context,
      builder: (context) => AddPersonDialog(onSuccess: _fetchPersons),
    );
  }
}

class _PersonCard extends StatelessWidget {
  final PersonProfile person;
  final VoidCallback onRefresh;

  const _PersonCard({required this.person, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: person.isWarning 
            ? Border.all(color: AppColors.emergency.withValues(alpha: 0.3), width: 2)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: person.isWarning ? AppColors.emergency.withValues(alpha: 0.1) : AppColors.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            person.isWarning ? Icons.warning_amber_rounded : Icons.person_rounded,
            color: person.isWarning ? AppColors.emergency : AppColors.primary,
            size: 28,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                person.name,
                style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16),
              ),
            ),
            if (person.isWarning)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.emergency,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'WARNING',
                  style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.white),
                ),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              person.relationshipLabel,
              style: GoogleFonts.poppins(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(height: 2),
            Text(
              'Last seen: ${person.lastSeenLabel}',
              style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (val) => _handleAction(context, val),
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'edit', child: Text('Edit Profile')),
            PopupMenuItem(
              value: 'warning', 
              child: Text(person.isWarning ? 'Remove Warning' : 'Mark as Warning'),
            ),
            const PopupMenuItem(value: 'delete', child: Text('Delete Record', style: TextStyle(color: AppColors.emergency))),
          ],
        ),
      ),
    );
  }

  void _handleAction(BuildContext context, String action) async {
    if (action == 'delete') {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Delete Person?'),
          content: Text('Are you sure you want to remove ${person.name} from the recognition database?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            TextButton(
              onPressed: () => Navigator.pop(context, true), 
              child: const Text('Delete', style: TextStyle(color: AppColors.emergency)),
            ),
          ],
        ),
      );
      if (confirm == true) {
        await PersonService.deletePerson(person.id!);
        onRefresh();
      }
    } else if (action == 'warning') {
      await PersonService.updatePerson(person.id!, {'isWarning': !person.isWarning});
      onRefresh();
    } else if (action == 'edit') {
       showDialog(
         context: context,
         builder: (context) => AddPersonDialog(
           onSuccess: onRefresh,
           existingPerson: person,
         ),
       );
    }
  }
}
