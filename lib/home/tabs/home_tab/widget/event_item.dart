
import 'package:athaar_app/home/tabs/home_tab/widget/event.dart';
import 'package:athaar_app/utils/app_colors.dart';
import 'package:athaar_app/utils/app_image.dart';
import 'package:athaar_app/utils/app_style.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class EventItem extends StatefulWidget {
  final int index;

  const EventItem({
    super.key,
    required this.index,
  });

  @override
  State<EventItem> createState() => _EventItemState();
}

class _EventItemState extends State<EventItem> {
  Event? event;
  String? errorMessage;


  @override
  void initState() {
    super.initState();
    loadEventsFile(widget.index);
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;




    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Color(0xffE2BE7F),
        image: DecorationImage(image: AssetImage(AppImage.eventBackGroundImage))
      ),
      clipBehavior: Clip.antiAlias,
      child: event == null
          ? Center(
        child: errorMessage != null
            ? Text(
          errorMessage!,
          style: AppStyle.bold16Black2,
        )
            : CircularProgressIndicator(
          color: AppColors.blackColor,
        ),
      )
          : Padding(
        padding: EdgeInsets.symmetric(
          vertical: height * 0.01,
        ),
        child: Column(
          spacing: height * 0.02,
          children: [

            Padding(
              padding:  EdgeInsets.symmetric(horizontal: width*0.01,vertical: height*0.01),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Image.asset(
                    AppImage.leftCornerImage,
                    scale: 3,
                    fit: BoxFit.contain,
                  ),

                  Expanded(
                    child: Text(
                      event!.title,
                      style: AppStyle.bold24Black2,
                      textAlign: TextAlign.start,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  Image.asset(
                    AppImage.rightCornerImage,
                    scale: 3,
                    fit: BoxFit.contain,
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding:  EdgeInsets.symmetric(horizontal: width*0.02),
                child: SingleChildScrollView(
                  child: Text(
                    event!.content,
                    style: AppStyle.bold16Black2,
                  ),
                ),
              ),
            ),
            Image.asset(AppImage.bottomImage,fit: BoxFit.fill,width: double.infinity,height:90,)
          ],
        ),
      ),
    );
  }

  Future<void> loadEventsFile(int index) async {
    try {
      final fileContent = await rootBundle.loadString(
        'assets/files/event-$index.txt',
      );

      final fileIndex = fileContent.indexOf('\n');

      if (fileIndex == -1) {
        throw const FormatException('Invalid event file format');
      }

      final title = fileContent.substring(0, fileIndex).trim();
      final content = fileContent.substring(fileIndex + 1).trim();

      if (!mounted) return;

      setState(() {
        event = Event(
          content: content,
          title: title,
        );
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Failed to load event.';
      });
    }
  }
}
