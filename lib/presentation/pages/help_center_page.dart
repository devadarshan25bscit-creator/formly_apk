import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/animations/success_animations.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/datasources/directory_form_seed.dart';
import '../../data/datasources/faq_seed.dart';
import '../../domain/entities/help_center_entity.dart';
import '../controllers/help_center_controller.dart';

/// Modern Help Centre featuring searchable FAQs, Contact Support,
/// Feedback (with star rating), and Report Incorrect Information workflows.
class HelpCenterPage extends StatefulWidget {
  const HelpCenterPage({
    super.key,
    required this.helpController,
  });

  final HelpCenterController helpController;

  @override
  State<HelpCenterPage> createState() => _HelpCenterPageState();
}

class _HelpCenterPageState extends State<HelpCenterPage> {
  static const String _supportEmail = 'support@formly.app';

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<FaqItemEntity> _filteredFaqs() {
    final query = _searchQuery.trim().toLowerCase();
    return FaqSeed.items.where((faq) {
      final matchesCat =
          _selectedCategory == 'All' || faq.category == _selectedCategory;
      if (!matchesCat) return false;
      if (query.isEmpty) return true;
      return faq.question.toLowerCase().contains(query) ||
          faq.answer.toLowerCase().contains(query) ||
          faq.category.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _copySupportEmail() async {
    await Clipboard.setData(const ClipboardData(text: _supportEmail));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copied $_supportEmail')),
    );
  }

  Future<void> _openSupportDialog() async {
    final result = await showDialog<({String subject, String message})>(
      context: context,
      builder: (_) => const _SupportDialog(),
    );

    if (result != null) {
      final ticket = await widget.helpController.submitTicket(
        type: HelpTicketType.support,
        subject: result.subject,
        message: result.message,
      );
      if (mounted) {
        await showSuccessDialog(
          context: context,
          badgeLabel: ticket.id,
          title: 'Request Sent!',
          message:
              'Your support request has been saved locally. Our team reviews requests promptly.',
          buttonLabel: 'Done',
          icon: Icons.support_agent_rounded,
        );
      }
    }
  }

  Future<void> _openFeedbackDialog() async {
    final result =
        await showDialog<({String message, int rating, String topic})>(
      context: context,
      builder: (_) => const _FeedbackDialog(),
    );

    if (result != null) {
      final ticket = await widget.helpController.submitTicket(
        type: HelpTicketType.feedback,
        subject: result.topic,
        message: result.message.trim().isEmpty
            ? 'Rated ${result.rating} / 5 stars (${result.topic})'
            : result.message,
        tag: result.topic,
        rating: result.rating,
      );
      if (mounted) {
        await showSuccessDialog(
          context: context,
          badgeLabel: ticket.id,
          title: 'Thank You!',
          message:
              'Your ${result.rating}-star feedback helps make Formly simpler for everyone.',
          buttonLabel: 'Done',
        );
      }
    }
  }

  Future<void> _openReportDialog() async {
    final result =
        await showDialog<({String form, String issueType, String details})>(
      context: context,
      builder: (_) => const _ReportDialog(),
    );

    if (result != null) {
      final ticket = await widget.helpController.submitTicket(
        type: HelpTicketType.reportInfo,
        subject: result.form,
        message: result.details,
        tag: result.issueType,
      );
      if (mounted) {
        await showSuccessDialog(
          context: context,
          badgeLabel: ticket.id,
          title: 'Report Recorded',
          message:
              'Thank you for helping keep fees, links, and form guides accurate.',
          buttonLabel: 'Done',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final categories = <String>{
      'All',
      for (final f in FaqSeed.items) f.category,
    }.toList();
    final faqs = _filteredFaqs();

    return ListenableBuilder(
      listenable: widget.helpController,
      builder: (context, _) {
        final tickets = widget.helpController.tickets;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Help Centre'),
          ),
          body: SingleChildScrollView(
            padding: AppSpacing.screenPadding,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppConstants.maxWizardWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Hero banner + live FAQ search
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isDark
                              ? const [Color(0xFF0F213B), Color(0xFF1A365D)]
                              : const [AppColors.navyDeep, AppColors.navyMedium],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusXl),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.white.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusMd,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.support_agent_rounded,
                                  color: AppColors.white,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  'How can we help you?',
                                  style:
                                      theme.textTheme.headlineSmall?.copyWith(
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Search FAQs, contact support, send feedback, or report outdated form details.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.white.withValues(alpha: 0.86),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextField(
                            controller: _searchController,
                            onChanged: (value) =>
                                setState(() => _searchQuery = value),
                            style: TextStyle(color: colorScheme.onSurface),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor:
                                  isDark ? AppColors.darkCard : AppColors.white,
                              hintText: 'Search FAQs (e.g. offline, sync, PAN)...',
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: _searchQuery.isNotEmpty
                                  ? IconButton(
                                      tooltip: 'Clear search',
                                      icon: const Icon(Icons.close_rounded),
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _searchQuery = '');
                                      },
                                    )
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Quick Action Support Options
                    const SectionHeader(
                      title: 'Support Options',
                      subtitle: 'Choose the quickest way to reach us.',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth >= 560;
                        final cards = [
                          _SupportActionCard(
                            icon: Icons.headset_mic_outlined,
                            title: 'Contact Support',
                            subtitle: 'Send a direct help ticket',
                            color: AppColors.navyPrimary,
                            onTap: _openSupportDialog,
                          ),
                          _SupportActionCard(
                            icon: Icons.rate_review_outlined,
                            title: 'Feedback',
                            subtitle: 'Rate & suggest features',
                            color: AppColors.feedbackAccent,
                            onTap: _openFeedbackDialog,
                          ),
                          _SupportActionCard(
                            icon: Icons.flag_outlined,
                            title: 'Report Info',
                            subtitle: 'Flag outdated fee or link',
                            color: AppColors.warning,
                            onTap: _openReportDialog,
                          ),
                        ];

                        if (isWide) {
                          return Row(
                            children: [
                              for (var i = 0; i < cards.length; i++) ...[
                                Expanded(child: cards[i]),
                                if (i < cards.length - 1)
                                  const SizedBox(width: AppSpacing.sm),
                              ],
                            ],
                          );
                        }

                        return Column(
                          children: [
                            for (var i = 0; i < cards.length; i++) ...[
                              cards[i],
                              if (i < cards.length - 1)
                                const SizedBox(height: AppSpacing.xs + 2),
                            ],
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),

                    // Direct email copy bar
                    Card(
                      child: ListTile(
                        leading: Icon(
                          Icons.email_outlined,
                          color: colorScheme.primary,
                        ),
                        title: const Text(_supportEmail),
                        subtitle: const Text('Response within 24 hours'),
                        trailing: IconButton(
                          tooltip: 'Copy support email',
                          onPressed: _copySupportEmail,
                          icon: Icon(
                            Icons.copy_rounded,
                            size: 18,
                            color: colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Searchable FAQs
                    const SectionHeader(
                      title: 'Frequently Asked Questions',
                      subtitle: 'Quick answers about Formly features.',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: categories.map((category) {
                          return Padding(
                            padding: const EdgeInsets.only(right: AppSpacing.xs),
                            child: FilterChip(
                              label: Text(category),
                              selected: _selectedCategory == category,
                              onSelected: (_) {
                                setState(() => _selectedCategory = category);
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (faqs.isEmpty)
                      EmptyStateView(
                        icon: Icons.help_outline_rounded,
                        title: 'No matching FAQs',
                        subtitle:
                            'Try a different keyword or send a direct support request above.',
                        actionLabel: 'Reset Search',
                        onAction: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                            _selectedCategory = 'All';
                          });
                        },
                      )
                    else
                      Column(
                        children: [
                          for (var i = 0; i < faqs.length; i++) ...[
                            Card(
                              clipBehavior: Clip.antiAlias,
                              child: Theme(
                                data: theme.copyWith(
                                  dividerColor: Colors.transparent,
                                ),
                                child: ExpansionTile(
                                  tilePadding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.md,
                                    vertical: 4,
                                  ),
                                  childrenPadding: const EdgeInsets.fromLTRB(
                                    AppSpacing.md,
                                    0,
                                    AppSpacing.md,
                                    AppSpacing.md,
                                  ),
                                  title: Text(
                                    faqs[i].question,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(fontSize: 14.5),
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      faqs[i].category,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                        color: colorScheme.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  children: [
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        faqs[i].answer,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (i < faqs.length - 1)
                              const SizedBox(height: AppSpacing.xs + 2),
                          ],
                        ],
                      ),

                    // Recent Tickets, Feedback & Reports
                    if (tickets.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xl),
                      const SectionHeader(
                        title: 'Your Recent Submissions',
                        subtitle: 'Saved locally on this device.',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      for (var i = 0; i < tickets.length; i++) ...[
                        Card(
                          child: ListTile(
                            title: Text(
                              tickets[i].subject,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontSize: 14.5,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 2),
                                Text(tickets[i].message),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    StatusBadge(
                                      label: tickets[i].type.displayName,
                                      color: colorScheme.primary,
                                    ),
                                    StatusBadge(
                                      label: tickets[i].id,
                                      color: colorScheme.secondary,
                                    ),
                                    Text(
                                      DateFormatter.formatRelative(
                                        tickets[i].createdAt,
                                      ),
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            trailing: IconButton(
                              tooltip: 'Delete entry',
                              onPressed: () {
                                widget.helpController
                                    .deleteTicket(tickets[i].id);
                              },
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 19,
                              ),
                            ),
                          ),
                        ),
                        if (i < tickets.length - 1)
                          const SizedBox(height: AppSpacing.xs + 2),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SupportActionCard extends StatelessWidget {
  const _SupportActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final fg = isDark ? Color.lerp(color, Colors.white, 0.58)! : color;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: AppSpacing.compactCardPadding,
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: isDark ? 0.25 : 0.11),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Icon(icon, color: fg, size: 21),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 14.5,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SupportDialog extends StatefulWidget {
  const _SupportDialog();

  @override
  State<_SupportDialog> createState() => _SupportDialogState();
}

class _SupportDialogState extends State<_SupportDialog> {
  final TextEditingController _subjectCtrl = TextEditingController();
  final TextEditingController _messageCtrl = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Contact Support'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Typical response time: within 24 hours.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _subjectCtrl,
                decoration: const InputDecoration(
                  labelText: 'Subject',
                  hintText: 'e.g. Question about checklist sync',
                ),
                validator: (val) => (val?.trim().isEmpty ?? true)
                    ? 'Subject is required'
                    : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _messageCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'How can we help?',
                  hintText: 'Describe your issue or question...',
                ),
                validator: (val) => (val?.trim().length ?? 0) < 10
                    ? 'Enter at least 10 characters'
                    : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              Navigator.of(context).pop((
                subject: _subjectCtrl.text,
                message: _messageCtrl.text,
              ));
            }
          },
          child: const Text('Send Request'),
        ),
      ],
    );
  }
}

class _FeedbackDialog extends StatefulWidget {
  const _FeedbackDialog();

  @override
  State<_FeedbackDialog> createState() => _FeedbackDialogState();
}

class _FeedbackDialogState extends State<_FeedbackDialog> {
  final TextEditingController _messageCtrl = TextEditingController();
  int _rating = 5;
  String _topic = 'Feature Idea';

  @override
  void dispose() {
    _messageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Share Feedback'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'How helpful is Formly?',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 6),
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                children: [
                  for (var star = 1; star <= 5; star++)
                    IconButton(
                      tooltip: 'Rate $star out of 5',
                      onPressed: () => setState(() => _rating = star),
                      icon: Icon(
                        star <= _rating
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: star <= _rating
                            ? Colors.amber.shade600
                            : Theme.of(context).colorScheme.outline,
                        size: 30,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: const [
                'Design',
                'Content',
                'Speed',
                'Feature Idea',
              ].map((item) {
                return ChoiceChip(
                  label: Text(item),
                  selected: _topic == item,
                  onSelected: (_) => setState(() => _topic = item),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _messageCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Your feedback',
                hintText: 'Tell us what you love or want improved...',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop((
            message: _messageCtrl.text,
            rating: _rating,
            topic: _topic,
          )),
          child: const Text('Submit Feedback'),
        ),
      ],
    );
  }
}

class _ReportDialog extends StatefulWidget {
  const _ReportDialog();

  @override
  State<_ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<_ReportDialog> {
  final TextEditingController _detailsCtrl = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String _selectedForm = DirectoryFormSeed.forms.first.title;
  String _issueType = 'Outdated Fee';

  @override
  void dispose() {
    _detailsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Report Information'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _selectedForm,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Form / Guide',
                ),
                items: DirectoryFormSeed.forms
                    .map(
                      (f) => DropdownMenuItem(
                        value: f.title,
                        child: Text(
                          f.title,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedForm = value);
                  }
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: const [
                  'Outdated Fee',
                  'Broken Link',
                  'Wrong Eligibility',
                  'Typo / Error',
                ].map((item) {
                  return ChoiceChip(
                    label: Text(item),
                    selected: _issueType == item,
                    onSelected: (_) => setState(() => _issueType = item),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _detailsCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'What needs correction?',
                  hintText: 'Share the correct fee, link, or detail...',
                ),
                validator: (val) => (val?.trim().length ?? 0) < 8
                    ? 'Enter at least 8 characters'
                    : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              Navigator.of(context).pop((
                form: _selectedForm,
                issueType: _issueType,
                details: _detailsCtrl.text,
              ));
            }
          },
          child: const Text('Submit Report'),
        ),
      ],
    );
  }
}
