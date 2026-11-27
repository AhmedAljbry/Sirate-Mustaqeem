import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:sirat_e_mustaqeem/src/features/home/widget/home_sliver_appbar.dart';
import 'package:sirat_e_mustaqeem/src/features/home/widget/home_sliver_list.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ScrollView();
  }
}

class ScrollView extends StatelessWidget {
  const ScrollView();

  @override
  Widget build(BuildContext context) {
    return const CustomScrollView(
      slivers: [HomeSliverAppbar(), HomeSliverList()],
    );
  }
}
