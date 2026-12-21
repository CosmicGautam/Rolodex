import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:rolodex/data/contact.dart';
import 'package:rolodex/data/contact_group.dart';
import 'package:rolodex/main.dart';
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
                  child:  ContactListDetail(listId: selectedListId),
                ),
              ]
              ),
            ),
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
    return SizedBox(
          width: 160,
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
        );
  }
}

class DeleteContactButton extends StatelessWidget{
  const DeleteContactButton ({super.key, this.listID});
  final int? listID;
  @override
  Widget build(BuildContext context){
    return SizedBox(
            width: 160,
            child: CupertinoButton.filled(
              child: const Text('Delete Contact'), 
              onPressed: (){
                Navigator.of(context).push(
                  CupertinoPageRoute<void>(builder: (context) => ContactDelete(listID: listID), ),
                );
              }),
          );
      }
}



class ContactDetailPage extends StatelessWidget {
  const ContactDetailPage({super.key, required this.contactId, this.listId});
  final int? listId;
  final int contactId;

  Contact? _findContact(List<ContactGroup> groups) {
    for (final group in groups) {
      for (final contact in group.contacts) {
        if (contact.id == contactId) {
          return contact;
        }
      }
    }
    return null;
  }

  Future<void> _confirmAndDelete(BuildContext context, Contact contact) async {
    final fullName = contact.mname == null
        ? '${contact.fname} ${contact.lname}'
        : '${contact.fname} ${contact.mname} ${contact.lname}';

    await showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: const Text('Delete Contact'),
        content: Text('Delete $fullName?'),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () {
              Navigator.of(dialogContext).pop(); // Close dialog
              contactGroupsModel.deleteContact(contact.id);
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop(); // Return from detail screen
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<ContactGroup>>(
      valueListenable: contactGroupsModel.listsNotifier,
      builder: (context, groups, _) {
        final contact = _findContact(groups);
        if (contact == null) {
          return const CupertinoPageScaffold(
            navigationBar: CupertinoNavigationBar(middle: Text('Contact')),
            child: Center(child: Text('Contact not found')),
          );
        }

        final displayName = [
          contact.fname,
          if (contact.mname != null) contact.mname!,
          contact.lname,
          if (contact.suffix != null) contact.suffix!,
        ].join(' ');

        return CupertinoPageScaffold(
          navigationBar: CupertinoNavigationBar(
            middle: Text(displayName),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CupertinoListSection.insetGrouped(
                    header: const Text('Details'),
                    children: [
                      CupertinoListTile(
                        title: const Text('First Name'),
                        additionalInfo: Text(contact.fname),
                      ),
                      if (contact.mname != null)
                        CupertinoListTile(
                          title: const Text('Middle Name'),
                          additionalInfo: Text(contact.mname!),
                        ),
                      CupertinoListTile(
                        title: const Text('Last Name'),
                        additionalInfo: Text(contact.lname),
                      ),
                      if (contact.suffix != null)
                        CupertinoListTile(
                          title: const Text('Suffix'),
                          additionalInfo: Text(contact.suffix!),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  CupertinoButton(
                    onPressed: () => _confirmAndDelete(context, contact),
                    child: const Text(
                      'Delete Contact',
                      style: TextStyle(color: CupertinoColors.destructiveRed),
                    ),
                  ),
                  const SizedBox(height: 24),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: const Text('Edit'),
                    onPressed: (){
                      Navigator.of(context).push(
                        CupertinoPageRoute<void>(
                          builder: (context)=> ContactFormPage(
                            initialContact: contact,
                            initialGroupId: listId,
                          )
                        )
                      );
                    },
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}