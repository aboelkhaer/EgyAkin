import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_patient_api/patient_api_models.dart' as v4;
import '../../v4_form/domain/form_models.dart' show OptionLabel;
import '../../v4_form/presentation/widgets/v4_question_field.dart'
    show LongOptionPicker;
import '../data/centers_api.dart';
import '../domain/egypt_governorates.dart';
import 'widgets/center_tiles.dart';
import 'widgets/choice_row.dart';

/// Search centers, or request a new one (unverified until an admin
/// approves it). Pops the chosen [v4.Center].
///
/// The search stays on top while the list scrolls. On a phone the sheet
/// keeps its full height, so it does not jump with every new result.
class CenterPicker extends StatefulWidget {
  const CenterPicker({
    super.key,
    required this.api,
    this.currentId,
    this.debounce = const Duration(milliseconds: 350),
    this.title,
  });

  final CentersApi api;
  final String? currentId;
  final Duration debounce;

  /// Sheet title; "Main center" when null (profile).
  final String? title;

  @override
  State<CenterPicker> createState() => _CenterPickerState();
}

class _CenterPickerState extends State<CenterPicker> {
  Timer? _timer;
  int _seq = 0;
  String _query = '';
  bool _loading = true;

  /// Null until the first answer; then the last one, also while the next is
  /// on its way.
  List<v4.Center>? _results;
  bool _requesting = false;
  String _name = '';
  String _governorate = '';
  String _city = '';
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _search();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _onQuery(String q) {
    _query = q.trim();
    _timer?.cancel();
    setState(() => _loading = true);
    _timer = Timer(widget.debounce, _search);
  }

  Future<void> _search() async {
    final seq = ++_seq;
    try {
      final list = await widget.api.centers(
        search: _query.isEmpty ? null : _query,
      );
      if (!mounted || seq != _seq) return;
      setState(() {
        _results = list;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted || seq != _seq) return;
      setState(() {
        // Not the centers of another search.
        _results = null;
        _loading = false;
        _error = centersErrorText(context, e);
      });
    }
  }

  Future<void> _request() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final center = await widget.api.requestCenter(
        name: _name.trim(),
        governorate: _governorate.trim().isEmpty ? null : _governorate.trim(),
        city: _city.trim().isEmpty ? null : _city.trim(),
      );
      if (center == null) throw StateError('no center');
      unawaited(AppAnalytics.track('center_requested', {}));
      if (mounted) Navigator.of(context).pop(center);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = centersErrorText(context, e);
      });
    }
  }

  Widget _title(BuildContext context, String text) => Semantics(
        header: true,
        child: Text(
          text,
          style: context.nlType.heading2.copyWith(
            fontSize: 18,
            color: context.nl.text,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) =>
      _requesting ? _requestForm(context) : _list(context);

  Widget _list(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final lang = context.currentLocale?.languageCode ?? 'en';
    final results = _results;
    return CustomScrollView(
      shrinkWrap: context.isDesktopLayout,
      slivers: [
        PinnedHeaderSliver(
          child: ColoredBox(
            color: c.surface,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  NLSheetHeader(
                    icon: Icons.local_hospital_outlined,
                    title: context.tr(widget.title ?? 'Main center'),
                    subtitle: context.tr('Search centers'),
                  ),
                  const SizedBox(height: 16),
                  NLTextField(
                    key: const ValueKey('center-search'),
                    label: '',
                    hint: context.tr('Hospital or unit name'),
                    initialValue: _query,
                    onChanged: _onQuery,
                    textInputAction: TextInputAction.search,
                    // On a phone the keyboard would hide the list.
                    autofocus: context.isDesktopLayout,
                    suffixIcon: _loading
                        ? const Padding(
                            padding: EdgeInsets.all(14),
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : Icon(Icons.search_rounded, color: c.muted),
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          sliver: SliverMainAxisGroup(
            slivers: [
              if (_error != null)
                SliverToBoxAdapter(
                  child: NLNotice(kind: NLNoticeKind.danger, text: _error!),
                )
              else if (results != null && results.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    key: const ValueKey('center-none'),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Column(
                      children: [
                        const NLIconTile(Icons.search_off_rounded, size: 56),
                        const SizedBox(height: 12),
                        Text(
                          context.tr('No center found'),
                          style: type.label.copyWith(color: c.text),
                        ),
                        Text(
                          context.tr(
                            'Try another spelling, or request it as a new center.',
                          ),
                          textAlign: TextAlign.center,
                          style: type.small.copyWith(color: c.muted),
                        ),
                      ],
                    ),
                  ),
                )
              else if (results == null && _loading)
                SliverList.separated(
                  itemCount: 6,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, _) => Container(
                    height: 68,
                    decoration: BoxDecoration(
                      color: c.segmentTrack,
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                )
              else if (results != null)
                SliverList.separated(
                  itemCount: results.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) => CenterTile(
                    rich: true,
                    key: ValueKey('center-pick-${results[i].id}'),
                    center: results[i],
                    language: lang,
                    selected: results[i].id == widget.currentId,
                    onTap: () => Navigator.of(context).pop(results[i]),
                  ),
                ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: NLSecondaryButton(
                    key: const ValueKey('center-request'),
                    label: context.tr('Request a new center'),
                    icon: Icons.add_rounded,
                    height: 48,
                    fontSize: 15,
                    onPressed: () => setState(() {
                      _requesting = true;
                      _error = null;
                      _name = _query;
                    }),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _requestForm(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconButton(
                  key: const ValueKey('center-request-back'),
                  tooltip: context.tr('Back to the list'),
                  onPressed: _saving
                      ? null
                      : () => setState(() {
                            _requesting = false;
                            _error = null;
                            // The list may still be waiting for an answer.
                            if (_results == null) {
                              _loading = true;
                              _search();
                            }
                          }),
                  icon: Icon(Icons.arrow_back_rounded, color: context.nl.text),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: _title(context, context.tr('Request a new center')),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              context.tr(
                'An admin reviews new centers. You can use it right away.',
              ),
              style: context.nlType.small.copyWith(color: context.nl.muted),
            ),
            const SizedBox(height: 16),
            NLTextField(
              key: const ValueKey('center-request-name'),
              label: context.tr('Center name'),
              required: true,
              initialValue: _name,
              onChanged: (v) => setState(() => _name = v),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: NLFieldLabel(context.tr('Governorate'))),
                const _Optional(),
              ],
            ),
            const SizedBox(height: 6),
            LongOptionPicker(
              key: const ValueKey('center-request-governorate'),
              pickerId: 'center-request-governorate',
              labels: egyptGovernorates.keys.toList(),
              names: {
                for (final g in egyptGovernorates.entries)
                  g.key: OptionLabel(en: g.key, ar: g.value),
              },
              selected: {if (_governorate.isNotEmpty) _governorate},
              onPick: (g) => setState(
                () => _governorate = g == _governorate ? '' : g,
              ),
            ),
            const SizedBox(height: 12),
            NLTextField(
              key: const ValueKey('center-request-city'),
              label: context.tr('City'),
              trailing: const _Optional(),
              initialValue: _city,
              onChanged: (v) => _city = v,
              textInputAction: TextInputAction.done,
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              NLNotice(kind: NLNoticeKind.danger, text: _error!),
            ],
            const SizedBox(height: 16),
            NLPrimaryButton(
              key: const ValueKey('center-request-send'),
              icon: Icons.send_rounded,
              label: context.tr('Send request'),
              arrow: false,
              loading: _saving,
              missing: [
                if (_name.trim().isEmpty)
                  context.tr('Center name')
                else if (_name.trim().length < 3)
                  nlAtLeast(context, context.tr('Center name'), 3),
              ],
              onPressed: _request,
            ),
          ],
        ),
      );
}

class _Optional extends StatelessWidget {
  const _Optional();

  @override
  Widget build(BuildContext context) => Text(
        context.tr('Optional'),
        style: context.nlType.small.copyWith(color: context.nl.muted),
      );
}
