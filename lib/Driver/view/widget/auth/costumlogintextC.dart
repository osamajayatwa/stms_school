import 'package:flutter/material.dart';

class CostumTextForm extends StatelessWidget {
  final String hinttext;
  final String labeltext;
  final IconData icondata;
  final TextEditingController? mycontroller;
  final String? Function(String?) valid;
  final bool isNumber;
  final bool? obscure;
  final void Function()? onTapIcon;
  final FocusNode? focusNode; // Add FocusNode parameter
  final Key? key; // Add Key parameter

  const CostumTextForm({
    this.key, // Include key in the constructor
    required this.hinttext,
    required this.labeltext,
    required this.icondata,
    this.mycontroller,
    required this.valid,
    required this.isNumber,
    this.obscure,
    this.onTapIcon,
    this.focusNode, // Include focusNode in the constructor
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(left: 10, right: 10),
      child: TextFormField(
        key: key, // Assign the key to the TextFormField
        focusNode: focusNode, // Assign the focusNode
        keyboardType: isNumber
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        validator: valid,
        controller: mycontroller,
        obscureText: obscure == null || obscure == false ? false : true,
        decoration: InputDecoration(
          floatingLabelBehavior: FloatingLabelBehavior.always,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 5, horizontal: 35),
          label: Text(labeltext),
          hintText: hinttext,
          hintStyle: const TextStyle(fontSize: 12),
          suffixIcon: InkWell(
            onTap: onTapIcon,
            child: Icon(icondata),
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
        ),
      ),
    );
  }
}
