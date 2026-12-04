import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../../backend/contacts_repository.dart';
import 'widgets/contact_avatar.dart';

// Screen that lists the phone's contacts so the user can choose which ones to import.
//
class ContactsImportPage extends StatefulWidget {
  const ContactsImportPage({
    super.key,
    required this.contacts,
    required this.alreadyImportedIds,
    this.thumbnails = const {},
  });

  final List<NativeContactRecord> contacts;
  final Set<String> alreadyImportedIds;
  // Photo thumbnails keyed by native contact id
  final Map<String, Uint8List> thumbnails;

  @override
  State<ContactsImportPage> createState() => _ContactsImportPageState();
}

class _ContactsImportPageState extends State<ContactsImportPage> {
  // Ids of the contacts the user has selected.
  final Set<String> _selected = {};

  //ead/clear the text field's content from code.
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override //garbage removal
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _isImported(NativeContactRecord c) =>
      widget.alreadyImportedIds.contains(c.nativeContactId);

  // Showing the list
  List<NativeContactRecord> get _visible {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return widget.contacts;
    return widget.contacts.where((c) {
      return c.name.toLowerCase().contains(q) ||
          (c.phoneNumber?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  void _toggle(NativeContactRecord c, bool? checked) {
    setState(() {
      if (checked == true) {
        _selected.add(c.nativeContactId);
      } else {
        _selected.remove(c.nativeContactId);
      }
    });
  }

  // "Select all" only affects the contacts currently visible
  void _toggleAll(List<NativeContactRecord> selectable, bool selectAll) {
    setState(() {
      for (final c in selectable) {
        if (selectAll) {
          _selected.add(c.nativeContactId);
        } else {
          _selected.remove(c.nativeContactId);
        }
      }
    });
  }

  void _submit() {
    final chosen = widget.contacts
        .where((c) => _selected.contains(c.nativeContactId))
        .toList();
    Navigator.pop(context, chosen);
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    final first = parts.first.isNotEmpty ? parts.first[0] : '?';
    final last = parts.length > 1 && parts.last.isNotEmpty ? parts.last[0] : '';
    return (first + last).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    final selectable = visible.where((c) => !_isImported(c)).toList();
    final selectedVisible =
        selectable.where((c) => _selected.contains(c.nativeContactId)).length;

    //true = all, false = none, null = some (shows a dash).
    final bool? allValue = selectable.isEmpty
        ? false
        : selectedVisible == selectable.length
            ? true
            : selectedVisible == 0
                ? false
                : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select contacts'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text('${_selected.length} selected'),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SearchBar(
              controller: _searchController,
              hintText: 'Search contacts',
              leading: const Icon(Icons.search),
              elevation: const WidgetStatePropertyAll(0),
              onChanged: (value) => setState(() => _query = value),
              trailing: [
                if (_query.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: 'Clear search',
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                  ),
              ],
            ),
          ),
          CheckboxListTile(
            tristate: true,
            value: allValue,
            onChanged: selectable.isEmpty
                ? null
                : (_) => _toggleAll(selectable, allValue != true),
            title: Text(_query.trim().isEmpty ? 'Select all' : 'Select all results'),
            controlAffinity: ListTileControlAffinity.leading,
          ),
          const Divider(height: 1),
          Expanded(
            child: visible.isEmpty
                ? const Center(child: Text('No contacts match your search.'))

                : ListView.builder(
                    itemCount: visible.length,
                    itemBuilder: (context, i) {
                      final c = visible[i];
                      final imported = _isImported(c);
                      return CheckboxListTile(
                        key: ValueKey(c.nativeContactId),
                        controlAffinity: ListTileControlAffinity.leading,
                        secondary: ContactAvatar(
                          photoBytes: widget.thumbnails[c.nativeContactId],
                          fallback: Text(_initials(c.name)),
                        ),
                        title: Text(c.name),
                        subtitle: Text(
                          imported
                              ? 'Already added'
                              : (c.phoneNumber ?? 'No phone number'),
                        ),
                        value: imported || _selected.contains(c.nativeContactId),
                        // null onChanged = disabled
                        onChanged: imported ? null : (v) => _toggle(c, v),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _selected.isEmpty ? null : _submit,
            child: Text(
              _selected.isEmpty
                  ? 'Import contacts'
                  : 'Import ${_selected.length} contact${_selected.length == 1 ? '' : 's'}',
            ),
          ),
        ),
      ),
    );
  }
}
