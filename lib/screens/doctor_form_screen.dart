import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/doctor.dart';

class DoctorFormScreen extends StatefulWidget {
  const DoctorFormScreen({super.key});

  @override
  State<DoctorFormScreen> createState() => _DoctorFormScreenState();
}

class _DoctorFormScreenState extends State<DoctorFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _notesController = TextEditingController();
  final _medicationsController = TextEditingController();
  final _specialtyController = TextEditingController(); // For "Otro"

  String? _selectedSpecialty;
  TimeOfDay? _timeFrom;
  TimeOfDay? _timeTo;
  final List<String> _selectedDays = [];
  bool _isPriority = false;

  final List<String> _specialties = [
    'Clínica médica',
    'Cardiología',
    'Neurología',
    'Gastroenterología',
    'Traumatología',
    'Dermatología',
    'Ginecología',
    'Urología',
    'Otorrinolaringología',
    'Neumonología',
    'Endocrinología',
    'Pediatría',
    'Psiquiatría',
    'Reumatología',
    'Alergia e inmunología',
    'Oftalmología',
    'Oncología',
    'Infectología',
    'Hematología',
    'Nefrología',
    'Nutrición',
    'Otro',
  ];

  final List<String> _days = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _notesController.dispose();
    _medicationsController.dispose();
    _specialtyController.dispose();
    super.dispose();
  }

  Future<void> _selectTime(bool isFrom) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        if (isFrom) {
          _timeFrom = picked;
        } else {
          _timeTo = picked;
        }
      });
    }
  }

  void _saveDoctor() {
    if (_formKey.currentState!.validate()) {
      if (_timeFrom == null || _timeTo == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Por favor ingrese el horario de atención'),
          ),
        );
        return;
      }
      if (_selectedDays.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Por favor seleccione al menos un día de atención'),
          ),
        );
        return;
      }

      final specialty = _selectedSpecialty == 'Otro'
          ? _specialtyController.text
          : _selectedSpecialty!;

      final newDoctor = Doctor(
        name: _nameController.text,
        specialty: specialty,
        address: _addressController.text,
        timeFrom: _timeFrom!.format(context),
        timeTo: _timeTo!.format(context),
        days: _selectedDays,
        phone: _phoneController.text,
        email: _emailController.text,
        notes: _notesController.text,
        medications: _medicationsController.text,
        isPriority: _isPriority,
      );

      final box = Hive.box<Doctor>('doctors');
      box.add(newDoctor);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Médico guardado correctamente')),
      );

      // Clear form
      _formKey.currentState!.reset();
      _nameController.clear();
      _addressController.clear();
      _phoneController.clear();
      _emailController.clear();
      _notesController.clear();
      _medicationsController.clear();
      _specialtyController.clear();
      setState(() {
        _selectedSpecialty = null;
        _timeFrom = null;
        _timeTo = null;
        _selectedDays.clear();
        _isPriority = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo Médico'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Mandatory Fields
              const Text(
                'Datos Obligatorios',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 10),

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nombre y Apellido',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Campo requerido' : null,
              ),
              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                value: _selectedSpecialty,
                decoration: const InputDecoration(
                  labelText: 'Especialidad',
                  border: OutlineInputBorder(),
                ),
                items: _specialties.map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (newValue) {
                  setState(() {
                    _selectedSpecialty = newValue;
                  });
                },
                validator: (value) =>
                    value == null ? 'Seleccione una especialidad' : null,
              ),
              if (_selectedSpecialty == 'Otro') ...[
                const SizedBox(height: 10),
                TextFormField(
                  controller: _specialtyController,
                  decoration: const InputDecoration(
                    labelText: 'Especifique otra especialidad',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Especifique la especialidad'
                      : null,
                ),
              ],
              const SizedBox(height: 10),

              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'Dirección',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Campo requerido' : null,
              ),
              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _selectTime(true),
                      child: Text(
                        _timeFrom == null
                            ? 'Horario Desde'
                            : 'Desde: ${_timeFrom!.format(context)}',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _selectTime(false),
                      child: Text(
                        _timeTo == null
                            ? 'Horario Hasta'
                            : 'Hasta: ${_timeTo!.format(context)}',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              const Text('Días de atención:'),
              Wrap(
                spacing: 5.0,
                children: _days.map((day) {
                  return FilterChip(
                    label: Text(day),
                    selected: _selectedDays.contains(day),
                    onSelected: (bool selected) {
                      setState(() {
                        if (selected) {
                          _selectedDays.add(day);
                        } else {
                          _selectedDays.remove(day);
                        }
                      });
                    },
                  );
                }).toList(),
              ),

              const Divider(height: 30, thickness: 2),

              // Optional Fields
              const Text(
                'Datos Opcionales',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 10),

              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Teléfono',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 10),

              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 10),

              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notas',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 10),

              TextFormField(
                controller: _medicationsController,
                decoration: const InputDecoration(
                  labelText: 'Medicamentos asignados',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 10),

              SwitchListTile(
                title: const Text('Prioritario'),
                value: _isPriority,
                onChanged: (bool value) {
                  setState(() {
                    _isPriority = value;
                  });
                },
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: _saveDoctor,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                ),
                child: const Text(
                  'Guardar Médico',
                  style: TextStyle(fontSize: 18),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
