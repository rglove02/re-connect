import 'package:flutter/material.dart';

Future<String?> showNewTagDialog(
  BuildContext context, {
    required Set<String> existing,
  }) {
    return showDialog<String>(
      context: context,
      builder: (context) => _NewTagDialog(existing: existing),
    );
}

class _NewTagDialog extends StatefulWidget {
  const _NewTagDialog({required this.existing});

  final Set<String> existing;

  @override
  State<_NewTagDialog> createState() => _NewTagDialogState();
}

class _NewTagDialogState extends State<_NewTagDialog> {
  String _name = '';

  String? get _error => widget.existing.contains(_name.toLowerCase())
    ? 'You already have this tag'
    : null;
  
  bool get _canAdd => _name.isNotEmpty && _error == null;

  void _add() => Navigator.pop(context, _name);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New tag'),
      content: TextField(
        autofocus: true,
        maxLength: 20,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: 'Tag name',
          hintText: 'e.g. Teammates',
          errorText: _error,
        ),
        onChanged: (value) => setState(() => _name = value.trim()),
        onSubmitted: (_) {
          if (_canAdd) _add();
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _canAdd ? _add : null,
          child: const Text('Add'),
        ),
      ],
    );
  }
}