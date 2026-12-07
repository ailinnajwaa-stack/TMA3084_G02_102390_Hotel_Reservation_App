import 'package:flutter/material.dart';
import 'room_list_page.dart';
import 'room_type.dart';
import 'validators.dart';
import 'map_page.dart';
import 'auth_page.dart';
import 'gemini_assistant_page.dart';

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({super.key, this.onReserve});

  final Future<void> Function(Map<String, Object?> data)? onReserve;

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  DateTime? _checkIn;
  double _guests = 2;
  RoomPreference _room = RoomPreference.double;
  bool _breakfast = false;
  bool _accepted = false;
  String? _dateError;
  String? _policyError;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial =
        _checkIn != null && !_checkIn!.isBefore(now) ? _checkIn! : now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (!mounted || picked == null) return;
    setState(() {
      _checkIn = picked;
      _dateError = null;
    });
  }

  Future<void> _submit() async {
    final formIsValid = _formKey.currentState!.validate();
    final dateError = validateCheckIn(_checkIn);
    final policyError = validateAgreement(_accepted);
    setState(() {
      _dateError = dateError;
      _policyError = policyError;
    });
    if (!formIsValid || dateError != null || policyError != null) return;

    final guest = _nameController.text.trim();
    final checkInText =
        MaterialLocalizations.of(context).formatShortDate(_checkIn!);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final save = widget.onReserve;
    if (save != null) {
      try {
        await save({
          'guestName': guest,
          'phone': _phoneController.text.trim(),
          'checkIn': _checkIn!.toIso8601String(),
          'guests': _guests.round(),
          'room': _room.name,
          'breakfast': _breakfast,
        });
      } catch (e) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              e is StateError
                  ? e.message
                  : 'Could not save the booking. Try again.',
            ),
          ),
        );
        return;
      }
    }

    messenger.showSnackBar(
      SnackBar(content: Text('Booking saved for $guest')),
    );
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => RoomListPage(
          preferred: _room,
          guests: _guests.round(),
          checkIn: checkInText,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final errorStyle = TextStyle(
      color: colorScheme.error,
      fontSize: 12,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book a Room'),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle),
            tooltip: 'Sign up or log in',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AuthPage()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.map),
            tooltip: 'Hotel map',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const MapPage()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.auto_awesome),
            tooltip: 'Gemini Assistant',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const GeminiAssistantPage()),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: 'Guest name',
                      prefixIcon: const Icon(Icons.person_outline),
                      filled: true,
                      fillColor: colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.35),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: validateName,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'Phone number',
                      prefixIcon: const Icon(Icons.phone_outlined),
                      filled: true,
                      fillColor: colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.35),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: validatePhone,
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_month),
                    label: Text(
                      _checkIn == null
                          ? 'Choose check-in date'
                          : MaterialLocalizations.of(context)
                              .formatShortDate(_checkIn!),
                    ),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    child: _dateError != null
                        ? Padding(
                            padding: const EdgeInsets.only(top: 6, left: 12),
                            child: Text(_dateError!, style: errorStyle),
                          )
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(height: 16),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: Text(
                      'Guests: ${_guests.round()}',
                      key: ValueKey<int>(_guests.round()),
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  Slider(
                    value: _guests,
                    min: 1,
                    max: 6,
                    divisions: 5,
                    label: _guests.round().toString(),
                    onChanged: (double value) =>
                        setState(() => _guests = value),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<RoomPreference>(
                    segments: const [
                      ButtonSegment(
                        value: RoomPreference.single,
                        label: Text('Single'),
                      ),
                      ButtonSegment(
                        value: RoomPreference.double,
                        label: Text('Double'),
                      ),
                      ButtonSegment(
                        value: RoomPreference.family,
                        label: Text('Family'),
                      ),
                    ],
                    selected: {_room},
                    onSelectionChanged: (Set<RoomPreference> next) =>
                        setState(() => _room = next.first),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    title: const Text('Include breakfast'),
                    value: _breakfast,
                    onChanged: (bool value) =>
                        setState(() => _breakfast = value),
                  ),
                  CheckboxListTile(
                    title: const Text('I accept the hotel policy'),
                    value: _accepted,
                    controlAffinity: ListTileControlAffinity.leading,
                    onChanged: (bool? value) {
                      setState(() {
                        _accepted = value ?? false;
                        _policyError = null;
                      });
                    },
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    child: _policyError != null
                        ? Padding(
                            padding: const EdgeInsets.only(left: 12),
                            child: Text(_policyError!, style: errorStyle),
                          )
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _submit,
                    child: const Text('Reserve'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}