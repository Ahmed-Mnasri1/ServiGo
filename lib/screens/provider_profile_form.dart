import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/pro_options.dart';
import '../l10n/strings.dart';
import '../widgets/switch_role.dart';
import '../models/account.dart';
import '../models/shop_place.dart';
import '../models/service_category.dart';
import '../state/app_state.dart';
import 'privacy_screen.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/small_widgets.dart';
import 'settings_screen.dart' show SettingsButton;

/// Screen "10 · Profil professionnel": the gauge and the form in three steps.
///
/// Shown alone right after the first sign in of a provider, then opened from
/// the "Profil" tab to edit ([embedded]: with a back arrow).
class ProviderProfileFormScreen extends StatelessWidget {
  const ProviderProfileFormScreen({
    super.key,
    this.embedded = false,
    this.onSaved,
  });

  final bool embedded;

  /// Called after a save; the provider app uses it to go back to the dashboard.
  final VoidCallback? onSaved;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.t('pro_profile')),
        automaticallyImplyLeading: embedded,
        actions: [
          Center(
            child: LanguageToggle(
              onTap: () => state.setLanguage(state.lang.other),
            ),
          ),
          const SettingsButton(),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProviderProfileForm(onSaved: onSaved),
              // Before the first save the user can still leave the form. From a
              // client account: back to it. From sign up: cancel (sign out).
              if (!state.provider.saved)
                Center(
                  child: state.pendingProvider
                      ? TextButton.icon(
                          key: const Key('back-to-client'),
                          onPressed: () => switchRole(context),
                          icon: const Icon(Icons.arrow_back_rounded),
                          label: Text(context.t('back_to_client')),
                        )
                      : TextButton.icon(
                          key: const Key('cancel-signup'),
                          onPressed: state.signOut,
                          icon: const Icon(Icons.close_rounded),
                          label: Text(context.t('cancel')),
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The form: 1 · my job, 2 · my area, 3 · my offer.
/// Everything is required: all fields, the profile photo, the diploma, the
/// CIN photo, working days and hours, and three work photos.
class ProviderProfileForm extends StatefulWidget {
  const ProviderProfileForm({super.key, this.onSaved});

  final VoidCallback? onSaved;

  @override
  State<ProviderProfileForm> createState() => _ProviderProfileFormState();
}

class _ProviderProfileFormState extends State<ProviderProfileForm> {
  static const _titles = ['step_job', 'step_area', 'step_offer'];

  // One form per step, so that each step is checked on its own.
  final _forms = List.generate(3, (_) => GlobalKey<FormState>());
  int _step = 0;

  late final TextEditingController _name;
  late final TextEditingController _years;
  // One field per workshop: an address, or a Google Maps link.
  final List<TextEditingController> _shops = [];
  final List<(double, double)?> _pins = [];
  late final TextEditingController _price;
  late final TextEditingController _description;
  bool _privacy = false;
  late final TextEditingController _whatsapp;
  String? _categoryId;
  String? _governorate;
  String? _city;
  late final Set<String> _services;
  late final Set<String> _areas;
  late final Set<int> _days;
  late final Set<String> _slots;
  bool _emergency = false;
  bool _sameWhatsapp = true;
  bool _hasShop = false;
  int? _locating;
  bool _servicesError = false;

  // Once a step was checked, missing non-text items (photos, days...) show.
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    final ProviderProfile p = AppScope.read(context).provider;
    _name = TextEditingController(text: p.name);
    _years = TextEditingController(text: p.years > 0 ? '${p.years}' : '');
    _price = TextEditingController(
      text: p.priceFrom > 0 ? '${p.priceFrom}' : '',
    );
    _description = TextEditingController(text: p.description);
    _whatsapp = TextEditingController(text: p.whatsapp);
    _privacy = p.privacyAccepted;
    _categoryId = p.categoryId;
    _governorate = p.governorate;
    _city = p.city;
    _services = {...p.services};
    _areas = {...p.areas};
    _days = {...p.days};
    _slots = {...p.slots};
    _emergency = p.emergency;
    _sameWhatsapp = p.whatsapp.isEmpty;
    _hasShop = p.hasShop;
    for (final s in p.shops) {
      _addShop(
        s.link.isNotEmpty ? s.link : s.text,
        s.hasPin ? (s.lat!, s.lng!) : null,
      );
    }
  }

  void _addShop([String text = '', (double, double)? pin]) {
    _shops.add(TextEditingController(text: text));
    _pins.add(pin);
  }

  /// Pins workshop [i] where the phone is now.
  Future<void> _usePosition(int i) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = context.t('pin_error');
    setState(() => _locating = i);
    final pos = await AppScope.read(context).location.current();
    if (!mounted) return;
    setState(() {
      _locating = null;
      if (pos != null) _pins[i] = pos;
    });
    if (pos == null) messenger.showSnackBar(SnackBar(content: Text(error)));
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _years,
      ..._shops,
      _price,
      _description,
      _whatsapp,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  bool _stepIsValid(int step) {
    final fieldsOk = _forms[step].currentState!.validate();
    final p = AppScope.read(context).provider;
    final servicesMissing =
        step == 0 && _categoryId != null && _services.isEmpty;
    setState(() {
      _checked = true;
      _servicesError = servicesMissing;
    });
    final extrasOk = switch (step) {
      0 =>
        !servicesMissing &&
            p.hasPhoto &&
            p.hasCertificate &&
            p.cinPhoto != null,
      2 => _days.isNotEmpty && _slots.isNotEmpty && p.gallery >= 3 && _privacy,
      _ => true,
    };
    return fieldsOk && extrasOk;
  }

  /// Opens the picker (gallery, Drive...) and hands the kept file to [set].
  Future<void> _pick(void Function(String path) set) async {
    final path = await AppScope.read(context).photos.pickOne();
    if (path != null) set(path);
  }

  Future<void> _addWorkPhotos() async {
    final state = AppScope.read(context);
    state.addWorkPhotos(await state.photos.pickMany());
  }

  void _next() {
    if (_stepIsValid(_step)) setState(() => _step++);
  }

  void _save() {
    // Every step is checked; the first wrong one is shown.
    for (var i = 0; i < 3; i++) {
      if (!_stepIsValid(i)) {
        setState(() => _step = i);
        return;
      }
    }
    AppScope.read(context).saveProvider(
      name: _name.text,
      categoryId: _categoryId!,
      governorate: _governorate!,
      years: int.tryParse(_years.text.trim()) ?? 0,
      services: _services.toList(),
      city: _city,
      areas: _areas.where((a) => a != _city).toList(),
      shops: [
        if (_hasShop)
          for (var i = 0; i < _shops.length; i++)
            if (_shops[i].text.trim().isNotEmpty)
              isMapsLink(_shops[i].text.trim())
                  ? ShopPlace(
                      link: _shops[i].text.trim(),
                      lat: _pins[i]?.$1,
                      lng: _pins[i]?.$2,
                    )
                  : ShopPlace(
                      text: _shops[i].text.trim(),
                      lat: _pins[i]?.$1,
                      lng: _pins[i]?.$2,
                    ),
      ],
      days: _days.toList()..sort(),
      slots: daySlots.where(_slots.contains).toList(),
      emergency: _emergency,
      priceFrom: int.tryParse(_price.text.trim()) ?? 0,
      description: _description.text.trim(),
      whatsapp: _sameWhatsapp ? '' : phoneDigits(_whatsapp.text),
      privacyAccepted: _privacy,
    );
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.t('saved'))));
    setState(() => _step = 0);
    widget.onSaved?.call();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = state.provider;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.t('step_of', {'a': '${_step + 1}'}),
          key: const Key('step-number'),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppTheme.orange,
          ),
        ),
        Text(
          context.t(_titles[_step]),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: context.navy,
          ),
        ),
        const SizedBox(height: 12),
        // The three steps stay in the tree: nothing typed is lost.
        for (var i = 0; i < 3; i++)
          Offstage(
            offstage: i != _step,
            child: Form(
              key: _forms[i],
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: switch (i) {
                  0 => _jobStep(context),
                  1 => _areaStep(context),
                  _ => _offerStep(context),
                },
              ),
            ),
          ),
        const SizedBox(height: 20),
        Row(
          children: [
            if (_step > 0)
              Expanded(
                child: OutlinedButton(
                  key: const Key('step-back'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                    foregroundColor: context.navy,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () => setState(() => _step--),
                  child: Text(context.t('previous')),
                ),
              ),
            if (_step > 0) const SizedBox(width: 12),
            Expanded(
              child: _step < 2
                  ? FilledButton(
                      key: const Key('step-next'),
                      onPressed: _next,
                      child: Text(context.t('next')),
                    )
                  : FilledButton(
                      key: const Key('save-profile'),
                      onPressed: _save,
                      child: Text(context.t('save')),
                    ),
            ),
          ],
        ),
        // When editing, a change can be saved from any step.
        if (p.saved && _step < 2)
          Center(
            child: TextButton(
              key: const Key('save-now'),
              onPressed: _save,
              child: Text(context.t('save')),
            ),
          ),
      ],
    );
  }

  // ---- step 1 : my job --------------------------------------------------------
  List<Widget> _jobStep(BuildContext context) {
    final state = AppScope.of(context);
    final lang = state.lang;
    final p = state.provider;
    return [
      Row(
        children: [
          InkWell(
            key: const Key('profile-photo'),
            customBorder: const CircleBorder(),
            onTap: () => _pick(state.setProfilePhoto),
            child: Container(
              width: 72,
              height: 72,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: p.hasPhoto
                    ? AppTheme.success.withValues(alpha: 0.12)
                    : context.card,
                border: Border.all(
                  color: p.hasPhoto
                      ? AppTheme.success
                      : Colors.blueGrey.shade200,
                ),
              ),
              child: p.hasPhoto
                  ? FilePhoto(p.photoPath!, icon: Icons.check_rounded)
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.photo_camera_outlined, color: context.navy),
                        Text(
                          context.t('photo'),
                          style: const TextStyle(fontSize: 11.5),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              context.t('photo_help'),
              style: TextStyle(fontSize: 13, color: AppTheme.muted),
            ),
          ),
        ],
      ),
      _err(!p.hasPhoto, 'photo_required'),
      _label(context.t('full_name')),
      TextFormField(
        key: const Key('pro-name'),
        controller: _name,
        textCapitalization: TextCapitalization.words,
        validator: (v) =>
            (v ?? '').trim().isEmpty ? context.t('name_required') : null,
      ),
      _label(context.t('trade')),
      DropdownButtonFormField<String>(
        key: const Key('pro-trade'),
        initialValue: _categoryId,
        isExpanded: true,
        items: [
          for (final c in ServiceCategory.all)
            DropdownMenuItem(value: c.id, child: Text(c.job(lang))),
        ],
        onChanged: (v) => setState(() {
          if (v != _categoryId) _services.clear();
          _categoryId = v;
          _servicesError = false;
        }),
        validator: (v) => v == null ? context.t('trade_required') : null,
      ),
      _label(context.t('my_services')),
      if (_categoryId == null)
        _help(context.t('services_pick_trade'))
      else
        _chips([
          for (final key in servicesByTrade[_categoryId]!.keys)
            (
              Key('service-$key'),
              serviceName(_categoryId!, key, lang),
              _services.contains(key),
              (bool on) => setState(() {
                on ? _services.add(key) : _services.remove(key);
                if (_services.isNotEmpty) _servicesError = false;
              }),
            ),
        ]),
      if (_servicesError)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            context.t('services_required'),
            style: const TextStyle(color: AppTheme.danger, fontSize: 12.5),
          ),
        ),
      _label(context.t('years_optional')),
      TextFormField(
        key: const Key('pro-years'),
        controller: _years,
        keyboardType: TextInputType.number,
        validator: (v) {
          final text = (v ?? '').trim();
          if (text.isEmpty) return context.t('field_required');
          final n = int.tryParse(text);
          return n == null || n < 1 || n > 60
              ? context.t('years_invalid')
              : null;
        },
      ),
      _label(context.t('certificate')),
      OutlinedButton.icon(
        key: const Key('pro-certificate'),
        onPressed: () => _pick(state.setCertificate),
        icon: Icon(
          p.hasCertificate
              ? Icons.check_circle_rounded
              : Icons.upload_file_rounded,
          color: p.hasCertificate ? AppTheme.success : context.navy,
        ),
        label: Text(
          context.t(p.hasCertificate ? 'certificate_added' : 'certificate_add'),
        ),
      ),
      _err(!p.hasCertificate, 'certificate_required'),
      _label(context.t('cin_photo')),
      OutlinedButton.icon(
        key: const Key('pro-cin'),
        onPressed: () => _pick(state.setCinPhoto),
        icon: Icon(
          p.cinPhoto == null
              ? Icons.badge_outlined
              : Icons.check_circle_rounded,
          color: p.cinPhoto == null ? context.navy : AppTheme.success,
        ),
        label: Text(
          p.cinPhoto == null
              ? context.t('cin_add')
              : p.cinPhoto!.split(RegExp(r'[\\/]')).last,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      const SizedBox(height: 6),
      _help(context.t('cin_help')),
      _err(p.cinPhoto == null, 'cin_required'),
    ];
  }

  // ---- step 2 : my area -------------------------------------------------------
  List<Widget> _areaStep(BuildContext context) {
    final lang = context.lang;
    final cities = _governorate == null
        ? const <String>[]
        : citiesByGovernorate[_governorate]!.keys.toList();
    return [
      _label(context.t('governorate')),
      DropdownButtonFormField<String>(
        key: const Key('pro-governorate'),
        initialValue: _governorate,
        isExpanded: true,
        items: [
          for (final g in tunisianGovernorates.keys)
            DropdownMenuItem(value: g, child: Text(governorateName(g, lang))),
        ],
        onChanged: (v) => setState(() {
          if (v != _governorate) {
            _city = null;
            _areas.clear();
          }
          _governorate = v;
        }),
        validator: (v) => v == null ? context.t('gov_required') : null,
      ),
      _label(context.t('city')),
      DropdownButtonFormField<String>(
        // a new list of cities when the governorate changes
        key: ValueKey('pro-city-$_governorate'),
        initialValue: _city,
        isExpanded: true,
        hint: _governorate == null ? Text(context.t('city_pick_gov')) : null,
        items: [
          for (final c in cities)
            DropdownMenuItem(
              value: c,
              child: Text(cityName(_governorate!, c, lang)),
            ),
        ],
        onChanged: (v) => setState(() {
          _city = v;
          _areas.remove(v);
        }),
        validator: (v) => v == null ? context.t('city_required') : null,
      ),
      if (cities.isNotEmpty) ...[
        _label(context.t('areas')),
        _chips([
          for (final c in cities.where((c) => c != _city))
            (
              Key('area-$c'),
              cityName(_governorate!, c, lang),
              _areas.contains(c),
              (bool on) =>
                  setState(() => on ? _areas.add(c) : _areas.remove(c)),
            ),
        ]),
      ],
      const SizedBox(height: 8),
      // Many trades travel to the client: a workshop is optional.
      SwitchListTile(
        key: const Key('pro-has-shop'),
        contentPadding: EdgeInsets.zero,
        title: Text(context.t('has_shop')),
        value: _hasShop,
        onChanged: (v) => setState(() {
          _hasShop = v;
          if (v && _shops.isEmpty) _addShop();
        }),
      ),
      if (_hasShop) ...[
        _help(context.t('shop_help2')),
        for (var i = 0; i < _shops.length; i++) ..._shopFields(context, i),
        TextButton.icon(
          key: const Key('pro-add-shop'),
          onPressed: () => setState(_addShop),
          icon: const Icon(Icons.add_rounded),
          label: Text(context.t('add_shop')),
        ),
      ],
    ];
  }

  /// The address (or link) of workshop [i], with its optional GPS pin.
  List<Widget> _shopFields(BuildContext context, int i) {
    final pin = _pins[i];
    return [
      _label(context.t('shop_or_link')),
      Row(
        children: [
          Expanded(
            child: TextFormField(
              key: Key('pro-shop-$i'),
              controller: _shops[i],
              maxLength: 200,
              decoration: const InputDecoration(counterText: ''),
              validator: (v) {
                final t = (v ?? '').trim();
                if (t.isEmpty) return context.t('field_required');
                // A link must be a Google Maps one: clients will open it.
                return t.startsWith('http') && !isMapsLink(t)
                    ? context.t('maps_link_invalid')
                    : null;
              },
            ),
          ),
          if (_shops.length > 1)
            IconButton(
              key: Key('pro-remove-shop-$i'),
              tooltip: context.t('remove_shop'),
              onPressed: () => setState(() {
                _shops.removeAt(i).dispose();
                _pins.removeAt(i);
              }),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      const SizedBox(height: 10),
      if (pin == null)
        OutlinedButton.icon(
          key: Key('pro-pin-$i'),
          onPressed: _locating != null ? null : () => _usePosition(i),
          icon: _locating == i
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.my_location_rounded),
          label: Text(context.t('pin_use')),
        )
      else
        ListTile(
          key: Key('pro-pin-saved-$i'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(
            Icons.check_circle_rounded,
            color: AppTheme.success,
          ),
          title: Text(context.t('pin_saved')),
          trailing: TextButton(
            onPressed: () => setState(() => _pins[i] = null),
            child: Text(context.t('pin_remove')),
          ),
        ),
      const SizedBox(height: 6),
      _help(context.t('pin_help')),
    ];
  }

  // ---- step 3 : my offer ------------------------------------------------------
  List<Widget> _offerStep(BuildContext context) {
    final state = AppScope.of(context);
    final lang = state.lang;
    return [
      _label(context.t('working_days')),
      _chips([
        for (final d in weekDays.keys)
          (
            Key('day-$d'),
            dayName(d, lang),
            _days.contains(d),
            (bool on) => setState(() => on ? _days.add(d) : _days.remove(d)),
          ),
      ]),
      _label(context.t('working_slots')),
      _chips([
        for (final s in daySlots)
          (
            Key('slot-$s'),
            context.t('slot_$s'),
            _slots.contains(s),
            (bool on) => setState(() => on ? _slots.add(s) : _slots.remove(s)),
          ),
      ]),
      _err(_days.isEmpty, 'days_required'),
      _err(_slots.isEmpty, 'slots_required'),
      const SizedBox(height: 8),
      SwitchListTile(
        key: const Key('pro-emergency'),
        contentPadding: EdgeInsets.zero,
        title: Text(context.t('emergency')),
        value: _emergency,
        onChanged: (v) => setState(() => _emergency = v),
      ),
      _label(context.t('price_from')),
      TextFormField(
        key: const Key('pro-price'),
        controller: _price,
        keyboardType: TextInputType.number,
        validator: (v) {
          final text = (v ?? '').trim();
          if (text.isEmpty) return context.t('field_required');
          final n = int.tryParse(text);
          return n == null || n < 1 || n > 9999
              ? context.t('price_invalid')
              : null;
        },
      ),
      _label(context.t('description')),
      TextFormField(
        key: const Key('pro-description'),
        controller: _description,
        minLines: 2,
        maxLines: 3,
        maxLength: 200,
        decoration: InputDecoration(hintText: context.t('description_hint')),
        validator: (v) =>
            (v ?? '').trim().isEmpty ? context.t('field_required') : null,
      ),
      CheckboxListTile(
        key: const Key('pro-wa-same'),
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(context.t('wa_same')),
        value: _sameWhatsapp,
        onChanged: (v) => setState(() => _sameWhatsapp = v ?? true),
      ),
      if (!_sameWhatsapp) ...[
        _label(context.t('wa_number')),
        TextFormField(
          key: const Key('pro-whatsapp'),
          controller: _whatsapp,
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(8),
          ],
          decoration: const InputDecoration(prefixText: '+216 '),
          validator: (v) {
            if (_sameWhatsapp) return null;
            final key = phoneErrorKey(v ?? '');
            return key == null ? null : context.t(key);
          },
        ),
      ],
      const SizedBox(height: 14),
      Row(
        children: [
          Expanded(
            child: Text(
              context.t('work_photos_count', {
                'n': '${state.provider.gallery}',
              }),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: context.navy,
              ),
            ),
          ),
          OutlinedButton.icon(
            key: const Key('form-add-photo'),
            onPressed: _addWorkPhotos,
            icon: const Icon(Icons.add_a_photo_outlined),
            label: Text(context.t('add')),
          ),
        ],
      ),
      _err(state.provider.gallery < 3, 'work_photos_required'),
      const SizedBox(height: 10),
      CheckboxListTile(
        key: const Key('pro-privacy'),
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(context.t('privacy_check')),
        subtitle: GestureDetector(
          key: const Key('read-privacy'),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const PrivacyPolicyScreen(),
            ),
          ),
          child: Text(
            context.t('privacy_read'),
            style: TextStyle(fontWeight: FontWeight.w800, color: context.navy),
          ),
        ),
        value: _privacy,
        onChanged: (v) => setState(() => _privacy = v ?? false),
      ),
      _err(!_privacy, 'privacy_required'),
    ];
  }

  // ---- small helpers ------------------------------------------------------------
  Widget _chips(List<(Key, String, bool, ValueChanged<bool>)> items) => Wrap(
    spacing: 8,
    runSpacing: 4,
    children: [
      for (final (key, label, selected, onSelected) in items)
        FilterChip(
          key: key,
          label: Text(label),
          selected: selected,
          selectedColor: AppTheme.orange.withValues(alpha: 0.18),
          onSelected: onSelected,
        ),
    ],
  );

  /// Red message for a missing item, shown once a step was checked.
  Widget _err(bool missing, String key) => !(_checked && missing)
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            context.t(key),
            style: const TextStyle(color: AppTheme.danger, fontSize: 12.5),
          ),
        );

  Widget _help(String text) =>
      Text(text, style: TextStyle(fontSize: 12.5, color: AppTheme.muted));

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 6),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w800,
        color: context.navy,
      ),
    ),
  );
}
