class VoiceCommandParser {
  static String parseCommand(String input) {
    final lower = input.toLowerCase();

    // Intent: Emergency / SOS
    if (lower.contains('help') || 
        lower.contains('emergency') || 
        lower.contains('fell down') || 
        lower.contains('sos')) {
      return '/emergency';
    }
    
    // Intent: Medicine Check / Reminders
    if (lower.contains('did i') || lower.contains('have i') || lower.contains('status')) {
      if (lower.contains('medicine') || lower.contains('pill') || lower.contains('meds')) {
        return '/reminder';
      }
    }

    // Intent: Explicit Navigation to Reminders
    if (lower.contains('medicine') || lower.contains('pill') || lower.contains('meds') || lower.contains('take my')) {
      return '/reminder';
    }

    // Intent: Task Guidance / Next Steps
    if (lower.contains('task') || 
        lower.contains('what should i do') || 
        lower.contains('next') || 
        lower.contains('do now')) {
      return '/task-guidance';
    }

    // Intent: Call / Family (Future)
    if (lower.contains('call') || lower.contains('family') || lower.contains('daughter') || lower.contains('son')) {
       // For now, map to call family logic if available, otherwise stay home
       return '';
    }

    return '';
  }
}

