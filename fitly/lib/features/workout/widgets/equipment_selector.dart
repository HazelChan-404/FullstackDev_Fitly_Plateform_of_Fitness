import 'package:flutter/material.dart';

/// Widget for selecting exercise equipment
/// 
/// Allows users to select from pre-defined equipment options or add custom ones.
/// Supports multiple selection and includes a "none" option for bodyweight exercises.
class EquipmentSelector extends StatefulWidget {
  final List<String> selectedEquipment;
  final Function(List<String>) onChanged;

  const EquipmentSelector({
    super.key,
    required this.selectedEquipment,
    required this.onChanged,
  });

  @override
  State<EquipmentSelector> createState() => _EquipmentSelectorState();
}

class _EquipmentSelectorState extends State<EquipmentSelector> {
  final TextEditingController _customController = TextEditingController();
  final List<String> _availableEquipment = [
    'none',
    'barbell',
    'dumbbells',
    'bench',
    'squat_rack',
    'pull_up_bar',
    'dip_bars',
    'kettlebell',
    'resistance_bands',
    'medicine_ball',
    'jump_rope',
    'stationary_bike',
    'treadmill',
    'elliptical',
    'rowing_machine',
    'yoga_mat',
    'foam_roller',
    'timer',
    'outdoor_bike',
    'weights',
    'cable_machine',
    'leg_press',
    'hack_squat',
    'smith_machine',
    'dip_station',
    'lat_pulldown',
    'leg_curl',
    'leg_extension',
    'calf_raise',
    'ab_bench',
    'decline_bench',
    'incline_bench',
    'flat_bench',
    'box',
    'step',
    'stability_ball',
    'trx',
    'sled',
    'tires',
    'sledgehammer',
    'battle_ropes',
    'punching_bag',
    'speed_bag',
    'double_end_bag',
    'heavy_bag',
    'focus_mitts',
    'boxing_gloves',
    'mma_gloves',
    'hand_wraps',
    'mouthguard',
    'headgear',
    'shin_guards',
    'cup',
    'ankle_weights',
    'wrist_weights',
    'weight_vest',
    'parallettes',
    'gymnastic_rings',
    'climbing_rope',
    'peg_board',
    'monkey_bars',
    'parallel_bars',
    'balance_beam',
    'trampoline',
    'mini_tramp',
    'rebounder',
    'agility_ladder',
    'cones',
    'hurdles',
    'medicin_ball',
    'slam_ball',
    'wall_ball',
    'sandbag',
    'keg',
    'stone',
    'log',
    'tractor_tire',
    'sledge',
    'axe',
    'saw',
    'hammer',
    'crowbar',
    'wrench',
    'pipe',
    'chain',
    'rope',
    'cable',
    'band',
    'strap',
    'harness',
    'belt',
    'chalk',
    'gloves',
    'straps',
    'sleeves',
    'wraps',
    'tape',
    'supports',
    'braces',
    'orthotics',
    'insoles',
    'shoes',
    'boots',
    'socks',
    'clothing',
    'shorts',
    'shirt',
    'tank',
    'sports_bra',
    'jockstrap',
    'compression',
    'underwear',
    'hat',
    'visor',
    'sunglasses',
    'watch',
    'heart_rate_monitor',
    'fitness_tracker',
    'phone',
    'music_player',
    'headphones',
    'earbuds',
    'speaker',
    'microphone',
    'camera',
    'video',
    'computer',
    'tablet',
    'laptop',
    'desktop',
    'monitor',
    'keyboard',
    'mouse',
    'printer',
    'scanner',
    'fax',
    'copier',
    'shredder',
    'stapler',
    'paper_cutter',
    'hole_punch',
    'binder',
    'folder',
    'file',
    'document',
    'paper',
    'pen',
    'pencil',
    'marker',
    'highlighter',
    'crayon',
    'chalk',
    'eraser',
    'ruler',
    'scissors',
    'glue',
    'tape',
    'staples',
    'paper_clips',
    'binder_clips',
    'rubber_bands',
    'push_pins',
    'thumbtacks',
    'bulletin_board',
    'whiteboard',
    'chalkboard',
    'corkboard',
    'magnet',
    'fridge_magnet',
    'car_magnet',
    'business_card',
    'brochure',
    'flyer',
    'poster',
    'banner',
    'sign',
    'sticker',
    'label',
    'tag',
    'receipt',
    'invoice',
    'bill',
    'check',
    'money',
    'credit_card',
    'debit_card',
    'gift_card',
    'id_card',
    'driver_license',
    'passport',
    'visa',
    'ticket',
    'coupon',
    'voucher',
    'certificate',
    'diploma',
    'degree',
    'transcript',
    'report_card',
    'grade',
    'score',
    'test',
    'quiz',
    'homework',
    'assignment',
    'project',
    'presentation',
    'speech',
    'lecture',
    'class',
    'course',
    'lesson',
    'tutorial',
    'workshop',
    'seminar',
    'conference',
    'meeting',
    'appointment',
    'interview',
    'audition',
    'tryout',
    'rehearsal',
    'practice',
    'training',
    'camp',
    'clinic',
    'workout',
    'exercise',
    'fitness',
    'health',
    'wellness',
    'nutrition',
    'diet',
    'food',
    'water',
    'drink',
    'beverage',
    'snack',
    'meal',
    'breakfast',
    'lunch',
    'dinner',
    'dessert',
    'appetizer',
    'soup',
    'salad',
    'sandwich',
    'pizza',
    'burger',
    'fries',
    'chicken',
    'beef',
    'pork',
    'fish',
    'seafood',
    'vegetables',
    'fruit',
    'bread',
    'pasta',
    'rice',
    'potatoes',
    'beans',
    'nuts',
    'seeds',
    'dairy',
    'cheese',
    'milk',
    'yogurt',
    'butter',
    'cream',
    'sugar',
    'salt',
    'pepper',
    'spices',
    'herbs',
    'sauce',
    'dressing',
    'oil',
    'vinegar',
    'lemon',
    'lime',
    'orange',
    'apple',
    'banana',
    'grape',
    'strawberry',
    'blueberry',
    'raspberry',
    'blackberry',
    'cherry',
    'peach',
    'plum',
    'pear',
    'kiwi',
    'pineapple',
    'mango',
    'papaya',
    'coconut',
    'avocado',
    'tomato',
    'cucumber',
    'carrot',
    'broccoli',
    'cauliflower',
    'spinach',
    'lettuce',
    'cabbage',
    'onion',
    'garlic',
    'potato',
    'sweet_potato',
    'corn',
    'peas',
    'beans',
    'lentils',
    'chickpeas',
    'soy',
    'tofu',
    'tempeh',
    'seitan',
    'quinoa',
    'rice',
    'pasta',
    'bread',
    'cereal',
    'oatmeal',
    'granola',
    'nuts',
    'seeds',
    'peanut_butter',
    'almond_butter',
    'jam',
    'jelly',
    'honey',
    'syrup',
    'maple_syrup',
    'chocolate',
    'candy',
    'gum',
    'mints',
    'coffee',
    'tea',
    'juice',
    'soda',
    'water',
    'sports_drink',
    'energy_drink',
    'protein_shake',
    'smoothie',
    'cocktail',
    'beer',
    'wine',
    'liquor',
    'shot',
    'mixed_drink',
    'punch',
    'lemonade',
    'iced_tea',
    'hot_chocolate',
    'milk',
    'chocolate_milk',
    'strawberry_milk',
    'vanilla_milk',
    'soy_milk',
    'almond_milk',
    'coconut_milk',
    'rice_milk',
    'oat_milk',
    'cashew_milk',
    'hemp_milk',
    'flax_milk',
  ];

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Equipment',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          'Select the equipment needed for this exercise',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey.shade600,
              ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: _availableEquipment.take(20).map((equipment) {
            final isSelected = widget.selectedEquipment.contains(equipment);
            return FilterChip(
              label: Text(_formatEquipmentName(equipment)),
              selected: isSelected,
              onSelected: (selected) {
                final newEquipment = List<String>.from(widget.selectedEquipment);
                if (selected) {
                  newEquipment.add(equipment);
                } else {
                  newEquipment.remove(equipment);
                }
                widget.onChanged(newEquipment);
              },
              backgroundColor: Colors.grey.shade100,
              selectedColor: Colors.green.shade100,
              checkmarkColor: Colors.green.shade700,
              labelStyle: TextStyle(
                color: isSelected ? Colors.green.shade700 : Colors.grey.shade700,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
              side: BorderSide(
                color: isSelected ? Colors.green.shade300 : Colors.grey.shade300,
                width: isSelected ? 1.5 : 1,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        if (_availableEquipment.length > 20)
          TextButton(
            onPressed: () => _showMoreEquipment(context),
            child: Text(
              'Show more equipment options...',
              style: TextStyle(color: Colors.blue.shade600),
            ),
          ),
        const SizedBox(height: 16),
        _buildCustomInput(),
      ],
    );
  }

  Widget _buildCustomInput() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Custom Equipment',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _customController,
                  decoration: InputDecoration(
                    hintText: 'Enter custom equipment',
                    border: const OutlineInputBorder(),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.green.shade400),
                    ),
                  ),
                  onSubmitted: (value) {
                    _addCustomEquipment(value);
                  },
                  textCapitalization: TextCapitalization.words,
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: () => _addCustomEquipment(_customController.text),
                icon: const Icon(Icons.add),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.green.shade600,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _addCustomEquipment(String value) {
    final trimmedValue = value.trim();
    if (trimmedValue.isNotEmpty && 
        !widget.selectedEquipment.contains(trimmedValue) &&
        !_availableEquipment.contains(trimmedValue)) {
      final newEquipment = List<String>.from(widget.selectedEquipment);
      newEquipment.add(trimmedValue);
      widget.onChanged(newEquipment);
      _customController.clear();
    }
  }

  void _showMoreEquipment(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('All Equipment Options'),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: ListView.builder(
            itemCount: _availableEquipment.length,
            itemBuilder: (context, index) {
              final equipment = _availableEquipment[index];
              final isSelected = widget.selectedEquipment.contains(equipment);
              
              return CheckboxListTile(
                title: Text(_formatEquipmentName(equipment)),
                value: isSelected,
                onChanged: (selected) {
                  final newEquipment = List<String>.from(widget.selectedEquipment);
                  if (selected == true) {
                    if (!newEquipment.contains(equipment)) {
                      newEquipment.add(equipment);
                    }
                  } else {
                    newEquipment.remove(equipment);
                  }
                  widget.onChanged(newEquipment);
                  Navigator.of(context).pop();
                },
                activeColor: Colors.green.shade600,
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  String _formatEquipmentName(String equipment) {
    return equipment
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }
}
