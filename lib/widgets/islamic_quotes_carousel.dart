import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/islamic_quotes.dart';
import '../services/localization_service.dart';

/// A swipeable, auto-advancing carousel of authentic Qur'anic verses and
/// hadith. The Arabic is always shown, and the translation plus reference
/// follow the app's selected language (English, Urdu, Hindi; Arabic shows the
/// Arabic reference only).
class IslamicQuotesCarousel extends StatefulWidget {
  const IslamicQuotesCarousel({super.key});

  @override
  State<IslamicQuotesCarousel> createState() => _IslamicQuotesCarouselState();
}

class _IslamicQuotesCarouselState extends State<IslamicQuotesCarousel> {
  static const Duration _autoPlayInterval = Duration(seconds: 10);

  final PageController _controller = PageController();
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _startAutoPlay();
  }

  void _startAutoPlay() {
    _timer?.cancel();
    _timer = Timer.periodic(_autoPlayInterval, (_) {
      if (!mounted || !_controller.hasClients) return;
      final next = (_index + 1) % islamicQuotes.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    if (!_controller.hasClients) return;
    _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _copyQuote(IslamicQuote quote, String languageCode) async {
    final buffer = StringBuffer()..writeln(quote.arabic);
    if (languageCode != 'ar') {
      buffer
        ..writeln()
        ..writeln(quote.translationFor(languageCode));
    }
    buffer
      ..writeln()
      ..write('\u2014 ${quote.referenceFor(languageCode)}');

    try {
      await Clipboard.setData(ClipboardData(text: buffer.toString()));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('copy_failed'.tr(context)),
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('copied'.tr(context)),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final theme = Theme.of(context);

    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_stories, color: Colors.teal, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'quran_hadith'.tr(context),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.teal,
                    ),
                  ),
                ),
                Text(
                  '${_index + 1}/${islamicQuotes.length}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                IconButton(
                  tooltip: 'copy'.tr(context),
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  onPressed: () =>
                      _copyQuote(islamicQuotes[_index], languageCode),
                ),
              ],
            ),
            SizedBox(
              height: 210,
              child: NotificationListener<ScrollNotification>(
                // Give the reader time whenever they swipe manually.
                onNotification: (notification) {
                  if (notification is ScrollStartNotification &&
                      notification.dragDetails != null) {
                    _startAutoPlay();
                  }
                  return false;
                },
                child: PageView.builder(
                  controller: _controller,
                  itemCount: islamicQuotes.length,
                  onPageChanged: (page) => setState(() => _index = page),
                  itemBuilder: (context, index) {
                    final quote = islamicQuotes[index];
                    return SingleChildScrollView(
                      child: _QuotePage(
                        quote: quote,
                        languageCode: languageCode,
                        isRtl: isRtl,
                      ),
                    );
                  },
                ),
              ),
            ),
            Row(
              children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: Icon(isRtl
                      ? Icons.chevron_right
                      : Icons.chevron_left),
                  onPressed: _index == 0
                      ? null
                      : () => _goTo(_index - 1),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(islamicQuotes.length, (i) {
                        final selected = i == _index;
                        return GestureDetector(
                          onTap: () => _goTo(i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            height: 6,
                            width: selected ? 18 : 6,
                            decoration: BoxDecoration(
                              color: selected
                                  ? Colors.teal
                                  : theme.colorScheme.outlineVariant,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: Icon(isRtl
                      ? Icons.chevron_left
                      : Icons.chevron_right),
                  onPressed: _index == islamicQuotes.length - 1
                      ? null
                      : () => _goTo(_index + 1),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuotePage extends StatelessWidget {
  final IslamicQuote quote;
  final String languageCode;
  final bool isRtl;

  const _QuotePage({
    required this.quote,
    required this.languageCode,
    required this.isRtl,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isArabic = languageCode == 'ar';
    final referenceStyle = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.w600,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Column(
        crossAxisAlignment:
            isRtl ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              quote.arabic,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 19,
                height: 1.9,
                fontWeight: FontWeight.w500,
                fontFamilyFallback: ['Noto Naskh Arabic', 'Amiri', 'serif'],
              ),
            ),
          ),
          const SizedBox(height: 10),
          if (!isArabic) ...[
            Directionality(
              textDirection:
                  isRtl ? TextDirection.rtl : TextDirection.ltr,
              child: Text(
                quote.translationFor(languageCode),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Icon(
                quote.kind == QuoteKind.hadith
                    ? Icons.format_quote
                    : Icons.menu_book,
                size: 13,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  quote.referenceFor(languageCode),
                  style: referenceStyle,
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
