import 'package:date_picker_timeline/date_picker_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:my_tasks/Screens/add_task_screen.dart';
import 'package:my_tasks/constances/colors.dart';
import 'package:my_tasks/main.dart';


class HomeScreen extends StatefulWidget {
 const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Set to today on first build, so the header shows the real date instead of
  // the 1 January 2023 the formatter falls back to when nothing is picked yet.
  late String myDate = DateFormat.yMMMMd().format(DateTime.now());

  @override
  Widget build(BuildContext context) {

  // Widget Calender (){
  //   final FixedExtentScrollController itemController =
  //   FixedExtentScrollController();
  //   return Container(
  //   //  alignment: Alignment.topRight,
  //       height: MediaQuery.of(context).size.height*0.7,
  //       width: double.infinity,
  //       padding: const EdgeInsets.symmetric(horizontal: 20.0),
  //       child: HorizontalCalendar(DateTime.now(),
  //           width: MediaQuery.of(context).size.width*.25,
  //         height: MediaQuery.of(context).size.height*0.15,
  //           selectionColor: myBlue,
  //           itemController: itemController,
  //      ));
  //   }

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: ThemingApp.of(context).isMode? Colors.white : Colors.black,
      leading:
      IconButton(
      onPressed: (){
        setState(() {

        });
        ThemingApp.of(context).changeMode();
      },
        icon: Icon(ThemingApp.of(context).isMode? Icons.nightlight_round : Icons.sunny,color: Colors.grey.withValues(alpha: 0.5)),),
      ),
      backgroundColor: ThemingApp.of(context).isMode? Colors.white : Colors.black,
      body:
      Material(
        type: MaterialType.transparency,
        child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Flexible so the date can shrink instead of pushing the
                // "+ Add Task" button off the right edge of a 390dp screen.
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text(myDate,
                          style: const TextStyle(
                              fontSize: 30,
                              color: Colors.grey
                          ),),
                      ),
                       Padding(
                        padding:const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text('Today',style: TextStyle(
                            color: ThemingApp.of(context).isMode? Colors.black : Colors.white,
                            fontSize: 30
                        ),),
                      )
                    ]
                ),
                ),
                MaterialButton(onPressed: ()
                {
                 Navigator.push(context, MaterialPageRoute(builder: (context)=> const AddTask()));
                 setState(() {
                   debugPrint(" I'm going to screen two");
                 });
                },
                  color: myBlue,
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  minWidth:MediaQuery.of(context).size.width*.35,
                  height: MediaQuery.of(context).size.height*0.06,
                  child: const Text('+ Add Task',
                    style: TextStyle(color: Colors.white,
                      fontSize: 20),),
                )
              ],
            ),

          ),
    Expanded(
    flex: 2,
    child: Container(
     height: MediaQuery.of(context).size.height*0.06,
      width: double.infinity,
   decoration: BoxDecoration(
     color : ThemingApp.of(context).isMode? Colors.white : Colors.black,


   ),
    // The calendar draws its day cells with InkWell, which needs a Material
    // ancestor; the surrounding Container has none.
    child: Material(
      type: MaterialType.transparency,
      child: DatePicker(
    DateTime.now(),
    width: MediaQuery.of(context).size.width*0.23,
      height: MediaQuery.of(context).size.height*0.6,
      initialSelectedDate: DateTime.now(),
    selectionColor: myBlue,
    selectedTextColor: ThemingApp.of(context).isMode?  Colors.black : Colors.white ,
    dateTextStyle: const TextStyle(
      fontSize: 24,
      color: Colors.grey
    ),
    monthTextStyle:const TextStyle(
        color: Colors.grey,
      fontSize: 24
    ),
    dayTextStyle: const TextStyle(
        fontSize: 22,

    color: Colors.grey
    ),
    onDateChange: (data){
    myDate = DateFormat.yMMMMd().format(data);
    ThemingApp.of(context).getTask(date: myDate.toString());
    debugPrint(ThemingApp.of(context).getTask(date: myDate).toString());
    debugPrint('success');

    setState(() {
      debugPrint(myDate);
    });
    },)),),),

          ThemingApp.of(context).tasksData.isEmpty?
          Expanded(
            flex: 9,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/images/—Pngtree—blue mobile phone layout free_4404519.png',
                  fit: BoxFit.cover,
                  height: MediaQuery.of(context).size.height*0.25,
                  width: MediaQuery.of(context).size.width*0.35,),
               const Text("You don't have any tasks yet",
               style: TextStyle(
                 color: Colors.grey,
                 fontSize: 19
               ),),
               const  Text("Add new tasks to make your day productive",
                 style: TextStyle(
                     color: Colors.grey,
                   fontSize: 19
                 ),),
              ],
            ),
          ) :
  // ListView
              Expanded(
                flex: 8,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ListView.separated(
                      itemBuilder: (context , index){
                        return
                        Container(
                          height:MediaQuery.of(context).size.width*0.30,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.grey.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(15.0),
                            border: Border.all(
                              width: 1,
                              color: Colors.black
                            )
                          ),
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(ThemingApp.of(context).tasksData[index]['title'],style: const TextStyle(
                                color: Colors.black,
                                  fontSize: 20
                                ),),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(ThemingApp.of(context).tasksData[index]['description'],style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 20
                                ),),
                              ),

                            ],
                          ),
                        );
                      },
                      separatorBuilder: (context ,index){
                      return  const SizedBox(
                          height: 8,
                        );
                      },
                      itemCount: ThemingApp.of(context).tasksData.length),
                ),
              )

        ],
      ),
      ),
    );
  }
}
