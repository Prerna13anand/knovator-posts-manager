import 'package:flutter/material.dart';
import '../../data/models/post_model.dart';

class PostTile extends StatelessWidget {
  final PostModel post;
  final VoidCallback onTap;

  const PostTile({
    super.key,
    required this.post,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      color: post.isRead ? Colors.white : Colors.yellow[100],
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Post ID badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: post.isRead ? Colors.grey[300] : Colors.amber[700],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '#${post.id}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: post.isRead ? Colors.grey[700] : Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Post title
              Text(
                post.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              // Read status indicator
              Row(
                children: [
                  Icon(
                    post.isRead ? Icons.check_circle : Icons.circle_outlined,
                    size: 16,
                    color: post.isRead ? Colors.green : Colors.grey,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    post.isRead ? 'Read' : 'Unread',
                    style: TextStyle(
                      fontSize: 12,
                      color: post.isRead ? Colors.green : Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
