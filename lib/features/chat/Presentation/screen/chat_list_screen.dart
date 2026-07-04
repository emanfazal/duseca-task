import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/appcolors.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  // Mock data representing the chats in image_74670d.png
  final List<Map<String, dynamic>> _chats = [
    {
      "name": "Melisa Thomas",
      "message": "Lorem ipsum dolor sit amet",
      "time": "10:44 AM",
      "isUnread": true,
      "avatar": "https://images.unsplash.com/photo-1544005313-94ddf0286df2"
    },
    {
      "name": "Melisa Thomas",
      "message": "Lorem ipsum dolor sit amet",
      "time": "10:44 AM",
      "isUnread": true,
      "avatar": "https://images.unsplash.com/photo-1494790108377-be9c29b29330"
    },
    {
      "name": "Melisa Thomas",
      "message": "Lorem ipsum dolor sit amet",
      "time": "10:44 AM",
      "isUnread": false,
      "avatar": "https://images.unsplash.com/photo-1438761681033-6461ffad8d80"
    },
    {
      "name": "Melisa Thomas",
      "message": "Lorem ipsum dolor sit amet",
      "time": "10:44 AM",
      "isUnread": false,
      "avatar": "https://images.unsplash.com/photo-1534528741775-53994a69daeb"
    },
    {
      "name": "Melisa Thomas",
      "message": "Lorem ipsum dolor sit amet",
      "time": "10:44 AM",
      "isUnread": false,
      "avatar": "https://images.unsplash.com/photo-1517841905240-472988babdf9"
    }
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textDark, size: 20),
          onPressed: () {},
        ),
        title: Text(
          "Chats",
          style: TextStyle(color: AppColors.textDark, fontSize: 18.sp, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Privacy Warning Banner
            Container(
              margin: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F9FF),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.volume_up, color: AppColors.primaryBlue, size: 20.r),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      "Do not disclose personal information, such as your home and work addresses, phone number, and full name.",
                      style: TextStyle(
                        color: AppColors.primaryBlue,
                        fontSize: 13.sp,
                        height: 1.4,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
              child: Text(
                "Chats",
                style: TextStyle(color: Colors.black38, fontSize: 14.sp, fontWeight: FontWeight.w500),
              ),
            ),

            Expanded(
              child: ListView.separated(
                physics: const BouncingScrollPhysics(),
                itemCount: _chats.length,
                separatorBuilder: (context, index) => Divider(height: 1.h, indent: 80.w, color: Colors.black12),
                itemBuilder: (context, index) {
                  final chat = _chats[index];
                  return Dismissible(
                    key: UniqueKey(),
                    direction: DismissDirection.endToStart,
                    onDismissed: (direction) {
                      setState(() {
                        _chats.removeAt(index);
                      });
                    },
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      color: const Color(0xFFFFEBEB),
                      child: Container(
                        padding: EdgeInsets.all(8.r),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD4D4),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: const Icon(Icons.delete, color: Colors.red),
                      ),
                    ),
                    child: ListTile(
                      contentPadding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 4.h),
                      leading: CircleAvatar(
                        radius: 26.r,
                        backgroundColor: Colors.black12,
                        backgroundImage: NetworkImage(chat['avatar']),
                      ),
                      title: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            chat['name'],
                            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: AppColors.textDark),
                          ),
                          Text(
                            chat['time'],
                            style: TextStyle(fontSize: 12.sp, color: Colors.black38),
                          ),
                        ],
                      ),
                      subtitle: Padding(
                        padding: EdgeInsets.only(top: 4.h),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              chat['message'],
                              style: TextStyle(fontSize: 14.sp, color: Colors.black54),
                            ),
                            if (chat['isUnread'])
                              CircleAvatar(radius: 4.r, backgroundColor: AppColors.primaryBlue),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}