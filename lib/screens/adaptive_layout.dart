import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:rolodex/screens/contact_groups.dart';
import 'package:rolodex/screens/contacts.dart';

const largeScreenMinWidth = 600;

class AdaptiveLayout extends StatefulWidget{
  const AdaptiveLayout({super.key});
  @override
  State<AdaptiveLayout> createState() => _AdaptiveLayoutState();
}

class _AdaptiveLayoutState extends State<AdaptiveLayout>{
  int selectedListId = 0;

  void _onContactListSelected(int listId){
      setState(() {
        selectedListId = listId;
      });
  }
  @override
  Widget build(BuildContext context){
    return LayoutBuilder(builder: (context, constraints){
      final isLargeScreen = constraints.maxWidth > largeScreenMinWidth;
      if(isLargeScreen){
        return _buildLargeScreenLayout();
      }else{
        return const ContactsGroupPage();
      }
    });
  }

  Widget _buildLargeScreenLayout(){
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.extraLightBackgroundGray,
      child: SafeArea(
        child: Row(
          children:[
            SizedBox(width:320,
            child: 
            ContactGroupsSidebar(
              selectedListId: selectedListId, 
              onListSelected: _onContactListSelected
              ),
            ),
            Container(width: 1, color: CupertinoColors.separator),
            Expanded(
              child: 
            Row(
              children:[
                Expanded(
                  child: ContactListDetail(listId: selectedListId),
                ),
                // Container(width: 1, color: CupertinoColors.separator),
                //   const Padding(padding: EdgeInsets.all(16),
                //   child: OpenContactFormButton(),
                //   ),
              ]
              )
        )
        ],
        ),
        ),
    );
  }
}

class OpenContactFormButton extends StatelessWidget{
  const OpenContactFormButton({super.key, this.selectedListId});
  final int? selectedListId;
  @override
  Widget build(BuildContext context){
    return CupertinoPageScaffold(
      child: SafeArea(child: Center(
        child: SizedBox(
          width: 200,
          child: CupertinoButton.filled(
            onPressed:(){
              Navigator.of(context).push(
                CupertinoPageRoute<void>(
                  builder: (context) => ContactFormPage(initialGroupId: selectedListId),
                )
              );
            },
            child: const Text(' Add Contact')
          ),
        ),
      )),
    );
  }
}