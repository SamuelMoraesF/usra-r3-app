import 'package:flutter/material.dart';

import '../data/database.dart';
import '../data/radio_channel.dart';
import 'grid_locator_field.dart';

class RepeaterSettings extends StatefulWidget {
  const RepeaterSettings({super.key, required this.database});

  final UsraDatabase database;

  @override
  State<RepeaterSettings> createState() => _RepeaterSettingsState();
}

class _RepeaterSettingsState extends State<RepeaterSettings> {
  late final _repeaters = widget.database.watchRepeaters();

  Future<void> _remove(Repeater repeater) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remover ${repeater.callsign}?'),
        content: const Text(
          'Os contatos já registrados continuarão no histórico.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await widget.database.deleteRepeater(repeater.id);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Falha ao remover a repetidora.')),
      );
    }
  }

  void _edit([Repeater? repeater]) {
    showDialog<void>(
      context: context,
      builder: (_) =>
          _RepeaterEditor(database: widget.database, repeater: repeater),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Repetidoras')),
    body: StreamBuilder<List<Repeater>>(
      stream: _repeaters,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Falha ao carregar as repetidoras.'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final repeaters = snapshot.data!;
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 88),
          itemCount: repeaters.length,
          itemBuilder: (context, index) {
            final repeater = repeaters[index];
            return ListTile(
              title: Text(repeater.callsign),
              subtitle: Text(
                'RX ${formatMhz(repeater.rxMhz)} MHz · TX ${formatMhz(repeater.txMhz)} MHz\n'
                '${repeater.grid ?? 'Grid a confirmar'}',
              ),
              isThreeLine: true,
              trailing: repeater.system
                  ? const Text('Sistema')
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Editar ${repeater.callsign}',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => _edit(repeater),
                        ),
                        IconButton(
                          tooltip: 'Remover ${repeater.callsign}',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _remove(repeater),
                        ),
                      ],
                    ),
            );
          },
        );
      },
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _edit,
      icon: const Icon(Icons.add),
      label: const Text('Adicionar repetidora'),
    ),
  );
}

class _RepeaterEditor extends StatefulWidget {
  const _RepeaterEditor({required this.database, this.repeater});

  final UsraDatabase database;
  final Repeater? repeater;

  @override
  State<_RepeaterEditor> createState() => _RepeaterEditorState();
}

class _RepeaterEditorState extends State<_RepeaterEditor> {
  late final _callsign = TextEditingController(text: widget.repeater?.callsign);
  late final _rx = TextEditingController(
    text: widget.repeater?.rxMhz.toString(),
  );
  late final _tx = TextEditingController(
    text: widget.repeater?.txMhz.toString(),
  );
  late final _grid = TextEditingController(text: widget.repeater?.grid);
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    for (final controller in [_callsign, _rx, _tx, _grid]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.database.saveRepeater(
        id: widget.repeater?.id,
        callsign: _callsign.text,
        rxMhz: double.tryParse(_rx.text.replaceAll(',', '.')) ?? double.nan,
        txMhz: double.tryParse(_tx.text.replaceAll(',', '.')) ?? double.nan,
        grid: _grid.text,
      );
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = switch (error) {
          ArgumentError(:final message) => message.toString(),
          StateError(:final message) => message,
          _ => 'Falha ao salvar a repetidora.',
        };
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.repeater == null ? 'Adicionar repetidora' : 'Editar repetidora',
    ),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _callsign,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(labelText: 'Indicativo'),
          ),
          for (final (controller, label) in [
            (_rx, 'RX (MHz)'),
            (_tx, 'TX (MHz)'),
          ])
            TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: label),
            ),
          GridLocatorField(controller: _grid, labelText: 'Grid da repetidora'),
          if (_error != null)
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: _saving ? null : () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: _saving ? null : _save,
        child: const Text('Salvar'),
      ),
    ],
  );
}
