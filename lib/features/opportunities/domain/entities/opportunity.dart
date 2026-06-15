/// The kinds of opportunities, each backed by its own Firestore collection.
enum OpportunityType {
  internship('internships', 'Internship'),
  hackathon('hackathons', 'Hackathon'),
  certification('certifications', 'Certification'),
  experience('experiences', 'Senior Experience');

  const OpportunityType(this.collection, this.label);
  final String collection;
  final String label;

  static OpportunityType fromCollection(String c) =>
      OpportunityType.values.firstWhere((t) => t.collection == c);
}

/// Unified domain entity across all opportunity collections.
class Opportunity {
  final String id;
  final OpportunityType type;
  final String title;
  final String description;
  final String organizer;
  final String? applyLink;
  final DateTime? deadline;
  final List<String> branchTags;
  final List<String> yearTags;
  final bool isActive;

  const Opportunity({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.organizer,
    this.applyLink,
    this.deadline,
    this.branchTags = const [],
    this.yearTags = const [],
    this.isActive = true,
  });
}
