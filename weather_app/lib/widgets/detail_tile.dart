import 'package:flutter/material.dart';


class DetailTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String? note;


  final VoidCallback? onTap;

  const DetailTile({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    this.note,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(

      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Icon(icon, size: 18, color: Colors.grey[700]),
                  const SizedBox(width: 6),
                  Text(title, style: TextStyle(color: Colors.grey[700])),
                ],
              ),
              const SizedBox(height: 6),
              Text(value, style: Theme.of(context).textTheme.headlineSmall),
              if (note != null)
                Text(note!, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}
