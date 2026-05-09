import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../cubits/habit/habit_cubit.dart';
import '../models/habit.dart';

class AddHabitScreen extends StatefulWidget {
  final Habit? habit;
  const AddHabitScreen({super.key, this.habit});

  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;

  String _emoji = '✅';
  String _color = '#6C63FF';
  List<int> _weekDays = [1, 2, 3, 4, 5, 6, 7];

  final _colors = ['#6C63FF', '#FF6584', '#43AA8B', '#F9C74F', '#F8961E', '#277DA1'];
  final _emojis = ['✅', '💪', '📚', '🏃', '💧', '🧘', '🎯', '🌙', '🍎', '💤'];
  final _dayNames = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.habit?.title ?? '');
    _descCtrl = TextEditingController(text: widget.habit?.description ?? '');
    if (_isEditing) {
      _emoji = widget.habit!.emoji;
      _color = widget.habit!.color;
      _weekDays = List.from(widget.habit!.weekDays);
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_weekDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Выберите хотя бы один день недели')),
      );
      return;
    }

    final habit = _isEditing
        ? widget.habit!.copyWith(
            title: _titleCtrl.text.trim(),
            description: _descCtrl.text.trim(),
            emoji: _emoji,
            color: _color,
            weekDays: _weekDays,
          )
        : Habit(
            id: '',
            title: _titleCtrl.text.trim(),
            description: _descCtrl.text.trim(),
            emoji: _emoji,
            weekDays: _weekDays,
            color: _color,
            createdAt: DateTime.now(),
          );

    if (_isEditing) {
      context.read<HabitCubit>().updateHabit(habit);
    } else {
      context.read<HabitCubit>().addHabit(habit);
    }
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(_isEditing ? 'Редактировать' : 'Новая привычка'),
        foregroundColor: Colors.black87,
        actions: [
          TextButton(
            onPressed: _submit,
            child: const Text('Сохранить', style: TextStyle(color: Color(0xFF6C63FF), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _buildEmojiPicker(),
            const SizedBox(height: 20),
            _buildCard(children: [
              TextFormField(
                controller: _titleCtrl,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.next,
                autocorrect: false,
                decoration: const InputDecoration(
                  labelText: 'Название привычки *',
                  border: InputBorder.none,
                  prefixIcon: Icon(Icons.edit_outlined),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Введите название';
                  if (v.trim().length < 3) return 'Минимум 3 символа';
                  return null;
                },
              ),
              const Divider(height: 1),
              TextFormField(
                controller: _descCtrl,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.done,
                autocorrect: false,
                decoration: const InputDecoration(
                  labelText: 'Описание (необязательно)',
                  border: InputBorder.none,
                  prefixIcon: Icon(Icons.notes_outlined),
                ),
                maxLines: 2,
              ),
            ]),
            const SizedBox(height: 20),
            _buildSectionTitle('Дни недели'),
            const SizedBox(height: 10),
            _buildWeekDayPicker(),
            const SizedBox(height: 20),
            _buildSectionTitle('Цвет'),
            const SizedBox(height: 10),
            _buildColorPicker(),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(
                _isEditing ? 'Сохранить изменения' : 'Создать привычку',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmojiPicker() {
    return Center(
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Color(int.parse(_color.replaceFirst('#', '0xFF'))).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(child: Text(_emoji, style: const TextStyle(fontSize: 40))),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: _emojis.map((e) => GestureDetector(
              onTap: () => setState(() => _emoji = e),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _emoji == e ? const Color(0xFF6C63FF).withValues(alpha: 0.15) : Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _emoji == e ? const Color(0xFF6C63FF) : Colors.grey.shade200,
                  ),
                ),
                child: Text(e, style: const TextStyle(fontSize: 22)),
              ),
            )).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekDayPicker() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (i) {
        final day = i + 1;
        final selected = _weekDays.contains(day);
        return GestureDetector(
          onTap: () {
            setState(() {
              selected ? _weekDays.remove(day) : _weekDays.add(day);
            });
          },
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: selected ? const Color(0xFF6C63FF) : Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? const Color(0xFF6C63FF) : Colors.grey.shade300,
              ),
            ),
            child: Center(
              child: Text(
                _dayNames[i],
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : Colors.grey.shade700,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildColorPicker() {
    return Row(
      children: _colors.map((c) {
        final selected = _color == c;
        final col = Color(int.parse(c.replaceFirst('#', '0xFF')));
        return GestureDetector(
          onTap: () => setState(() => _color = c),
          child: Container(
            margin: const EdgeInsets.only(right: 10),
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: col,
              shape: BoxShape.circle,
              border: Border.all(color: selected ? Colors.black54 : Colors.transparent, width: 3),
            ),
            child: selected ? const Icon(Icons.check, color: Colors.white, size: 18) : null,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15));
  }
}
