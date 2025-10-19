import 'package:flutter/material.dart';

/// Widget for editing exercise instructions
/// 
/// Provides a dynamic interface for adding, editing, and removing
/// exercise instructions with validation and character limits.
class InstructionsEditor extends StatefulWidget {
  final List<String> instructions;
  final Function(List<String>) onChanged;

  const InstructionsEditor({
    super.key,
    required this.instructions,
    required this.onChanged,
  });

  @override
  State<InstructionsEditor> createState() => _InstructionsEditorState();
}

class _InstructionsEditorState extends State<InstructionsEditor> {
  late List<TextEditingController> _controllers;
  final List<FocusNode> _focusNodes = [];
  final Map<int, bool> _isExpanded = {};

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  @override
  void didUpdateWidget(InstructionsEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.instructions.length != widget.instructions.length) {
      _disposeControllers();
      _initializeControllers();
    }
  }

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }

  void _initializeControllers() {
    _controllers = widget.instructions.map((instruction) {
      return TextEditingController(text: instruction);
    }).toList();
    
    // Ensure at least one instruction field
    if (_controllers.isEmpty) {
      _controllers.add(TextEditingController());
    }
    
    // Initialize focus nodes
    _focusNodes.clear();
    for (int i = 0; i < _controllers.length; i++) {
      _focusNodes.add(FocusNode());
    }
    
    // Initialize expanded state
    _isExpanded.clear();
    for (int i = 0; i < _controllers.length; i++) {
      _isExpanded[i] = false;
    }
  }

  void _disposeControllers() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final focusNode in _focusNodes) {
      focusNode.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Instructions',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.purple.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${widget.instructions.length}/10 steps',
                style: TextStyle(
                  color: Colors.purple.shade700,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Provide step-by-step instructions for performing this exercise',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey.shade600,
              ),
        ),
        const SizedBox(height: 12),
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _controllers.length,
          onReorder: _onReorder,
          itemBuilder: (context, index) {
            return _buildInstructionField(index);
          },
        ),
        if (_controllers.length < 10)
          _buildAddInstructionButton(),
      ],
    );
  }

  Widget _buildInstructionField(int index) {
    final controller = _controllers[index];
    final focusNode = _focusNodes[index];
    final isExpanded = _isExpanded[index] ?? false;
    final characterCount = controller.text.length;
    final isOverLimit = characterCount > 200;
    
    return ReorderableDragStartListener(
      key: ValueKey('instruction_$index'),
      index: index,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          border: Border.all(
            color: isOverLimit 
                ? Colors.red.shade300 
                : focusNode.hasFocus 
                    ? Colors.purple.shade300 
                    : Colors.grey.shade300,
            width: isOverLimit ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
          color: isOverLimit 
              ? Colors.red.shade50 
              : Colors.grey.shade50,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInstructionHeader(index),
            TextField(
              controller: controller,
              focusNode: focusNode,
              decoration: InputDecoration(
                hintText: 'Step ${index + 1}',
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(12),
                hintStyle: TextStyle(
                  color: Colors.grey.shade500,
                  fontStyle: FontStyle.italic,
                ),
              ),
              maxLines: isExpanded ? null : 2,
              minLines: 1,
              maxLength: 200,
              onChanged: (value) {
                _updateInstructions();
                setState(() {});
              },
              textCapitalization: TextCapitalization.sentences,
            ),
            _buildInstructionFooter(index, characterCount, isOverLimit),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructionHeader(int index) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.purple.shade100,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(7),
          topRight: Radius.circular(7),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.purple.shade600,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Step ${index + 1}',
              style: TextStyle(
                color: Colors.purple.shade700,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
          if (_controllers.length > 1)
            IconButton(
              icon: Icon(
                Icons.remove_circle_outline,
                color: Colors.red.shade600,
                size: 20,
              ),
              onPressed: () => _removeInstruction(index),
              tooltip: 'Remove instruction',
              visualDensity: VisualDensity.compact,
            ),
          IconButton(
            icon: Icon(
              _isExpanded[index] ?? false 
                  ? Icons.expand_less 
                  : Icons.expand_more,
              color: Colors.purple.shade600,
              size: 20,
            ),
            onPressed: () {
              setState(() {
                _isExpanded[index] = !(_isExpanded[index] ?? false);
              });
            },
            tooltip: _isExpanded[index] ?? false 
                ? 'Collapse' 
                : 'Expand',
            visualDensity: VisualDensity.compact,
          ),
          ReorderableDragStartListener(
            index: index,
            child: Icon(
              Icons.drag_handle,
              color: Colors.purple.shade600,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionFooter(int index, int characterCount, bool isOverLimit) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(7),
          bottomRight: Radius.circular(7),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Character count: $characterCount/200',
            style: TextStyle(
              color: isOverLimit 
                  ? Colors.red.shade600 
                  : Colors.grey.shade600,
              fontSize: 12,
              fontWeight: isOverLimit ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          if (isOverLimit)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.warning_outline,
                  color: Colors.red.shade600,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  'Too long',
                  style: TextStyle(
                    color: Colors.red.shade600,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildAddInstructionButton() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _controllers.length < 10 ? _addInstruction : null,
              icon: const Icon(Icons.add),
              label: Text(
                _controllers.length < 10 
                    ? 'Add Step' 
                    : 'Maximum steps reached',
                style: TextStyle(
                  color: _controllers.length < 10 
                      ? Colors.purple.shade600 
                      : Colors.grey.shade400,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: _controllers.length < 10 
                      ? Colors.purple.shade300 
                      : Colors.grey.shade300,
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _addInstruction() {
    if (_controllers.length < 10) {
      setState(() {
        _controllers.add(TextEditingController());
        _focusNodes.add(FocusNode());
        _isExpanded[_controllers.length - 1] = false;
      });
      
      // Focus on the new field
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _focusNodes.last.requestFocus();
      });
    }
  }

  void _removeInstruction(int index) {
    if (_controllers.length > 1) {
      setState(() {
        _controllers[index].dispose();
        _focusNodes[index].dispose();
        _controllers.removeAt(index);
        _focusNodes.removeAt(index);
        
        // Update expanded state indices
        final newExpandedState = <int, bool>{};
        int newIndex = 0;
        for (int i = 0; i <= _isExpanded.keys.length; i++) {
          if (i != index) {
            newExpandedState[newIndex] = _isExpanded[i] ?? false;
            newIndex++;
          }
        }
        _isExpanded.clear();
        _isExpanded.addAll(newExpandedState);
      });
      _updateInstructions();
    }
  }

  void _onReorder(int oldIndex, int newIndex) {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    
    setState(() {
      // Reorder controllers
      final controller = _controllers.removeAt(oldIndex);
      _controllers.insert(newIndex, controller);
      
      // Reorder focus nodes
      final focusNode = _focusNodes.removeAt(oldIndex);
      _focusNodes.insert(newIndex, focusNode);
      
      // Reorder expanded state
      final expandedState = _isExpanded[oldIndex] ?? false;
      _isExpanded.clear();
      
      int currentIndex = 0;
      for (int i = 0; i <= _isExpanded.keys.length; i++) {
        if (i == oldIndex) {
          // Skip the old index
        } else if (currentIndex == newIndex) {
          _isExpanded[currentIndex] = expandedState;
          currentIndex++;
        } else {
          _isExpanded[currentIndex] = _isExpanded[i] ?? false;
          currentIndex++;
        }
      }
    });
    
    _updateInstructions();
  }

  void _updateInstructions() {
    final instructions = _controllers
        .map((controller) => controller.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();
    widget.onChanged(instructions);
  }
}
