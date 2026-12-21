import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:rolodex/data/contact.dart';
import 'package:rolodex/data/contact_group.dart';
import 'package:rolodex/screens/adaptive_layout.dart';
import 'package:rolodex/screens/contacts.dart';
import '../main.dart';


class ContactsGroupPage extends StatelessWidget{
  const ContactsGroupPage ({super.key});
  @override
  Widget build(BuildContext context){
    return _ContactGroupsView(
      onListSelected: (list) => Navigator.of(context).push(
        CupertinoPageRoute(
          builder: (context) => ContactsListPage(listId: list.id),
          ),
        )
    );
  }
}



class _ContactGroupsView extends StatelessWidget{
  const _ContactGroupsView({required this.onListSelected, this.selectedListId});

  final int? selectedListId;
  final void Function(ContactGroup) onListSelected;

  @override
  Widget build(BuildContext context){
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.extraLightBackgroundGray,
      child: CustomScrollView(
        slivers: [
          const CupertinoSliverNavigationBar(largeTitle: Text('Lists'),
          transitionBetweenRoutes: false,
          ),
          SliverFillRemaining(
            child: ValueListenableBuilder(
              valueListenable: contactGroupsModel.listsNotifier,
              builder: (context, contactLists, child){
                const groupIcon = Icon(
                  CupertinoIcons.group,
                  weight: 900,
                  size: 32,
                );
                const pairIcon =Icon(
                  CupertinoIcons.person_2,
                  weight: 900,
                  size: 24,
                );
                return CupertinoListSection.insetGrouped(
                  header: const Text('iPhone'),
                  children:[
                    for(final ContactGroup contactList in contactLists)
                      CupertinoListTile(
                        leading: contactList.id == 0 ? groupIcon: pairIcon,
                        title: Text(contactList.label),
                        trailing: _buildTrailing(contactList.contacts, context),
                        onTap: () => onListSelected(contactList),
                    ),
                    Padding(padding: EdgeInsetsGeometry.all(16),
                        child: OpenContactFormButton( selectedListId: selectedListId),
                        ),
                    Padding(padding: EdgeInsetsGeometry.all(16),
                        child: DeleteContactButton(),
                        ),

                        
                  ]
                );
              }
            ) 
          )
        ],
      ),
    );
  }
}

Widget _buildTrailing(List<Contact> contacts, BuildContext context){
  final TextStyle style = CupertinoTheme.of(context).textTheme.textStyle
  .copyWith(color: CupertinoColors.systemGrey);
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(contacts.length.toString(), style: style),
      const Icon(
        CupertinoIcons.forward,
        color: CupertinoColors.systemGrey3,
        size: 18,
      )
    ],
  );
}


class ContactGroupsSidebar extends StatelessWidget{
  const ContactGroupsSidebar({
    super.key,
    required this.selectedListId,
    required this.onListSelected,
  });
  final int selectedListId;
  final void Function(int) onListSelected;
  @override
  Widget build(BuildContext context){
    return _ContactGroupsView(
      selectedListId: selectedListId,
      onListSelected: (list) => onListSelected(list.id),
    );
  }
}

