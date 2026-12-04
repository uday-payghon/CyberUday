import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import 'premium_citizen_style.dart';

typedef CitizenSearchEntry = ({
  String title,
  String description,
  IconData icon,
  VoidCallback open,
});

Future<void> showCitizenSearch(
  BuildContext context,
  AppLocalizations l,
  List<CitizenSearchEntry> entries,
) async {
  var query = '';
  final result = await showDialog<CitizenSearchEntry>(
    context: context,
    animationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : null,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        final matches = entries
            .where(
              (entry) => query
                  .split(RegExp(r'\s+'))
                  .every(
                    (word) => '${entry.title} ${entry.description}'
                        .toLowerCase()
                        .contains(word),
                  ),
            )
            .toList(growable: false);
        return Dialog(
          shape: const RoundedRectangleBorder(
            borderRadius: CitizenPalette.radius,
          ),
          insetPadding: const EdgeInsets.all(16),
          child: SizedBox(
            width: 510,
            height: 432,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          autofocus: true,
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            labelText: l.premiumSearch,
                            prefixIcon: const Icon(Icons.search),
                          ),
                          onChanged: (value) => setState(
                            () => query = value.trim().toLowerCase(),
                          ),
                          onSubmitted: (_) {
                            if (matches.isNotEmpty) {
                              Navigator.pop(context, matches.first);
                            }
                          },
                        ),
                      ),
                      IconButton(
                        onPressed: Navigator.of(context).pop,
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).closeButtonLabel,
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (matches.isEmpty)
                    Expanded(child: Center(child: Text(l.premiumSearchEmpty)))
                  else
                    Expanded(
                      child: ListView.builder(
                        itemCount: matches.length,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        itemBuilder: (context, index) {
                          final entry = matches[index];
                          return ListTile(
                            leading: Icon(
                              entry.icon,
                              color: CitizenPalette.deep,
                            ),
                            title: Text(entry.title),
                            subtitle: entry.description.isEmpty
                                ? null
                                : Text(
                                    entry.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                            trailing: const Icon(Icons.arrow_forward, size: 18),
                            onTap: () => Navigator.pop(context, entry),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
  if (context.mounted) result?.open();
}
