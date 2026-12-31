class GrievanceChecklistItem {
  const GrievanceChecklistItem({
    required this.id,
    required this.title,
    required this.description,
  });

  final String id;
  final String title;
  final String description;
}

class GrievanceDocumentChecklist {
  const GrievanceDocumentChecklist({
    required this.requiredItems,
    required this.optionalItems,
  });

  final List<GrievanceChecklistItem> requiredItems;
  final List<GrievanceChecklistItem> optionalItems;
}

GrievanceDocumentChecklist grievanceDocumentChecklistFor(String category) {
  return switch (category) {
    'Education' => const GrievanceDocumentChecklist(
        requiredItems: [
          GrievanceChecklistItem(
            id: 'education-service-reference',
            title: 'School or education-service reference',
            description:
                'Note the institution or service and the relevant dates.',
          ),
          GrievanceChecklistItem(
            id: 'education-issue-summary',
            title: 'Issue summary and timeline',
            description:
                'Describe what happened and the outcome you are seeking.',
          ),
        ],
        optionalItems: [
          GrievanceChecklistItem(
            id: 'education-enrollment-record',
            title: 'Enrollment or student record',
            description:
                'Include only if relevant; avoid unnecessary personal details.',
          ),
          GrievanceChecklistItem(
            id: 'education-notices',
            title: 'Relevant notices or correspondence',
            description:
                'For example, a fee notice, school letter, or earlier response.',
          ),
          GrievanceChecklistItem(
            id: 'education-prior-complaint',
            title: 'Earlier complaint reference',
            description: 'Add the response too, if you have one.',
          ),
        ],
      ),
    'Banking' => const GrievanceDocumentChecklist(
        requiredItems: [
          GrievanceChecklistItem(
            id: 'bank-service-reference',
            title: 'Bank and masked service or transaction reference',
            description:
                'Never include a password, PIN, full card number, or full '
                'account number.',
          ),
          GrievanceChecklistItem(
            id: 'bank-issue-summary',
            title: 'Issue summary and timeline',
            description:
                'Note relevant dates and the outcome you are seeking.',
          ),
        ],
        optionalItems: [
          GrievanceChecklistItem(
            id: 'bank-statement',
            title: 'Relevant statement or transaction receipt',
            description:
                'Keep only the relevant entries and mask unrelated details.',
          ),
          GrievanceChecklistItem(
            id: 'bank-prior-complaint',
            title: 'Earlier bank complaint reference',
            description: 'Include any response, if available.',
          ),
          GrievanceChecklistItem(
            id: 'bank-correspondence',
            title: 'Relevant bank correspondence',
            description: 'Redact sensitive information before sharing.',
          ),
        ],
      ),
    'Electricity' => const GrievanceDocumentChecklist(
        requiredItems: [
          GrievanceChecklistItem(
            id: 'electricity-service-reference',
            title: 'Provider and masked service reference',
            description:
                'Note the provider and a connection or customer reference.',
          ),
          GrievanceChecklistItem(
            id: 'electricity-issue-summary',
            title: 'Issue summary and dates',
            description:
                'Describe the supply, billing, or connection issue and when '
                'it occurred.',
          ),
        ],
        optionalItems: [
          GrievanceChecklistItem(
            id: 'electricity-bill',
            title: 'Relevant bill or service notice',
            description: 'Include only the pages or details related to the issue.',
          ),
          GrievanceChecklistItem(
            id: 'electricity-meter-record',
            title: 'Relevant meter or outage record',
            description: 'Add readings, dates, or photos if applicable.',
          ),
          GrievanceChecklistItem(
            id: 'electricity-prior-complaint',
            title: 'Earlier provider complaint reference',
            description: 'Include any response, if available.',
          ),
        ],
      ),
    'Transport' => const GrievanceDocumentChecklist(
        requiredItems: [
          GrievanceChecklistItem(
            id: 'transport-service-details',
            title: 'Transport service or journey details',
            description:
                'Note the operator, route or vehicle, and relevant date/time.',
          ),
          GrievanceChecklistItem(
            id: 'transport-issue-summary',
            title: 'Incident summary and timeline',
            description:
                'Describe what happened and the outcome you are seeking.',
          ),
        ],
        optionalItems: [
          GrievanceChecklistItem(
            id: 'transport-ticket',
            title: 'Ticket, pass, or booking reference',
            description: 'Include only if relevant and available.',
          ),
          GrievanceChecklistItem(
            id: 'transport-prior-complaint',
            title: 'Earlier operator complaint reference',
            description: 'Include any response, if available.',
          ),
          GrievanceChecklistItem(
            id: 'transport-evidence',
            title: 'Relevant receipt, notice, or evidence',
            description: 'Share only material that is safe and relevant.',
          ),
        ],
      ),
    'Consumer grievance' => const GrievanceDocumentChecklist(
        requiredItems: [
          GrievanceChecklistItem(
            id: 'consumer-purchase-reference',
            title: 'Seller and product or service reference',
            description: 'Note an order or other reference, if available.',
          ),
          GrievanceChecklistItem(
            id: 'consumer-issue-summary',
            title: 'Issue summary and timeline',
            description:
                'Describe the concern and the outcome you are seeking.',
          ),
        ],
        optionalItems: [
          GrievanceChecklistItem(
            id: 'consumer-proof-of-purchase',
            title: 'Receipt, invoice, or warranty',
            description: 'Include only the details relevant to the concern.',
          ),
          GrievanceChecklistItem(
            id: 'consumer-correspondence',
            title: 'Seller or provider correspondence',
            description: 'Include earlier responses, if available.',
          ),
          GrievanceChecklistItem(
            id: 'consumer-evidence',
            title: 'Relevant photos or other evidence',
            description: 'Redact personal details that are not needed.',
          ),
        ],
      ),
    _ => const GrievanceDocumentChecklist(
        requiredItems: [
          GrievanceChecklistItem(
            id: 'general-service-reference',
            title: 'Service or provider reference',
            description: 'Note the service and relevant dates.',
          ),
          GrievanceChecklistItem(
            id: 'general-issue-summary',
            title: 'Issue summary and timeline',
            description: 'Describe the concern and outcome you are seeking.',
          ),
        ],
        optionalItems: [
          GrievanceChecklistItem(
            id: 'general-supporting-records',
            title: 'Relevant supporting records',
            description: 'For example, a notice, receipt, or correspondence.',
          ),
          GrievanceChecklistItem(
            id: 'general-prior-complaint',
            title: 'Earlier complaint reference',
            description: 'Include any response, if available.',
          ),
        ],
      ),
  };
}
