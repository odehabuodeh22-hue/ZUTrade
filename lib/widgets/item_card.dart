import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/item_model.dart';
import '../screens/item_details_screen.dart';

class ItemCard extends StatelessWidget {
  final ItemModel item;
  const ItemCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ItemDetailsScreen(item: item)),
        );
      },
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. صورة المنتج (تم التعديل هنا)
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                child: item.isDigital // <-- إضافة هذا الشرط
                    ? Container( // إذا كان رقمياً، اعرض أيقونة PDF ثابتة
                        color: Colors.red.shade50, // لون خلفية خفيف لـ PDF
                        child: Center(
                          child: Icon(
                            Icons.picture_as_pdf, // أيقونة PDF
                            size: 50,
                            color: Colors.red.shade400, // لون أيقونة PDF
                          ),
                        ),
                      )
                    : item.images.isNotEmpty // إذا كان غير رقمي ولديه صور
                        ? CachedNetworkImage(
                            imageUrl: item.images.first,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            placeholder: (context, url) =>
                                const Center(child: CircularProgressIndicator()),
                            errorWidget: (context, url, error) => const Icon(
                              Icons.broken_image,
                              size: 50,
                              color: Colors.grey,
                            ),
                          )
                        : Container( // إذا كان غير رقمي وليس لديه صور
                            color: Colors.red.shade50,
                            child: const Center(
                              child:
                                  Icon(Icons.picture_as_pdf, size: 40, color: Color.fromARGB(255, 250, 84, 84)),
                            ),
                          ),
              ),
            ),
            // 2. التفاصيل
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // السعر أو مجاني
                  Text(
                    item.price == 0 ? "FREE" : "${item.price} JOD",
                    style: TextStyle(
                      color: item.price == 0
                          ? Colors.green
                          : const Color(0xFF1E88E5),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // اسم الكلية بخط صغير
                  Text(
                    item.faculty['name'] ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
