
import 'package:athaar_app/home/tabs/home_tab/widget/event_item.dart';
import 'package:athaar_app/utils/app_colors.dart';
import 'package:athaar_app/utils/app_routes.dart';
import 'package:athaar_app/utils/app_style.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:material_ui/material_ui.dart';

class EventsList extends StatelessWidget {
  const EventsList({super.key});

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
backgroundColor: AppColors.blackColor,
        title:
               Text(
                'Egyptian Events',
                style: AppStyle.bold18White,
              ),

      ),
      body: Padding(
        padding:  EdgeInsets.symmetric(vertical: height*0.02),
        child: CarouselSlider(
          options: CarouselOptions(
            height: height * 0.66,
            viewportFraction: 0.85,
            enlargeCenterPage: true,
            enableInfiniteScroll: true
          ),
          items: List.generate(8, (index) {
            return EventItem(index: index + 1);
          }),
        ),
      ),
    );
  }
}
