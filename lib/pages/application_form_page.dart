
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ApplicationFormPage extends StatefulWidget {
  const ApplicationFormPage({super.key});

  @override
  State<ApplicationFormPage> createState() => _ApplicationFormPageState();
}

class _ApplicationFormPageState extends State<ApplicationFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _aboutController = TextEditingController();

  bool _is14 = false;
  String? _gender;
  String? _direction;
  double _days = 3;
  DateTime? _arrivalDate;
  bool _certificate = false;
  bool _isLoading = false;

  final List<String> _directions = [
    'Программирование',
    'Дизайн',
    'Кибербезопасность',
    'Искусственный интеллект',
    'Data Science',
  ];

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null) {
      setState(() {
        _arrivalDate = date;
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_is14 || _gender == null || _direction == null ||
        _arrivalDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Заполните все обязательные поля'),
        ),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Сначала войдите в аккаунт')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await FirebaseDatabase.instance
          .ref('applications')
          .child(user.uid)
          .set({
        'fullName': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'is14': _is14,
        'gender': _gender,
        'direction': _direction,
        'days': _days.toInt(),
        'arrivalDate': _arrivalDate!.toIso8601String(),
        'certificate': _certificate,
        'about': _aboutController.text.trim(),
        'createdAt': DateTime.now().toIso8601String(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Заявка успешно отправлена!'),
        ),
      );

    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _aboutController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Форма участия ROS'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Заявка на участие',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'ФИО',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Введите ФИО'
                        : null,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Электронная почта',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                validator: (value) {
                  if (value == null || !value.contains('@')) {
                    return 'Введите корректный Email';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 15),

              CheckboxListTile(
                title: const Text('Мне исполнилось 14 лет'),
                value: _is14,
                onChanged: (value) {
                  setState(() => _is14 = value ?? false);
                },
                controlAffinity: ListTileControlAffinity.leading,
              ),

              const SizedBox(height: 10),
              const Text(
                'Пол',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              RadioListTile<String>(
                title: const Text('Мужской'),
                value: 'Мужской',
                groupValue: _gender,
                onChanged: (value) {
                  setState(() => _gender = value);
                },
              ),

              RadioListTile<String>(
                title: const Text('Женский'),
                value: 'Женский',
                groupValue: _gender,
                onChanged: (value) {
                  setState(() => _gender = value);
                },
              ),

              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                value: _direction,
                decoration: const InputDecoration(
                  labelText: 'Направление',
                  border: OutlineInputBorder(),
                ),
                items: _directions.map((direction) {
                  return DropdownMenuItem(
                    value: direction,
                    child: Text(direction),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _direction = value);
                },
              ),

              const SizedBox(height: 20),

              Text(
                'Количество дней участия: ${_days.toInt()}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),

              Slider(
                value: _days,
                min: 1,
                max: 14,
                divisions: 13,
                label: _days.toInt().toString(),
                onChanged: (value) {
                  setState(() => _days = value);
                },
              ),

              const SizedBox(height: 10),

              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Дата прибытия'),
                subtitle: Text(
                  _arrivalDate == null
                      ? 'Дата не выбрана'
                      : '${_arrivalDate!.day}.${_arrivalDate!.month}.${_arrivalDate!.year}',
                ),
                trailing: const Icon(Icons.calendar_month),
                onTap: _selectDate,
              ),

              const SizedBox(height: 10),

              SwitchListTile(
                title: const Text('Нужен сертификат'),
                value: _certificate,
                onChanged: (value) {
                  setState(() => _certificate = value);
                },
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: _aboutController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Немного о себе',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : const Text(
                          'Отправить заявку',
                          style: TextStyle(fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
