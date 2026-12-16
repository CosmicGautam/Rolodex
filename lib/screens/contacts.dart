import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/material.dart';
import 'package:rolodex/data/contact_group.dart';
import 'package:rolodex/main.dart';
import 'package:rolodex/data/contact.dart';
class ContactsListPage extends StatelessWidget{
  const ContactsListPage({super.key, required this.listId});
  final int listId;
  
  @override
  Widget build(BuildContext context){
    return _ContactsListsView(listId: listId);
  }
}

class _ContactsListsView extends StatelessWidget{
  const _ContactsListsView({
    required this.listId,
    this.automaticallyImplyLeading = true,
  });
  final int listId;
  final bool automaticallyImplyLeading;

  @override
  Widget build(BuildContext context){
    return CupertinoPageScaffold(
      child: ValueListenableBuilder<List<ContactGroup>>(
        valueListenable: contactGroupsModel.listsNotifier, 
        builder: (context, contactGroups, child){
          final contactList = contactGroupsModel.findContactList(listId);
          final contacts = contactList?.alphabetizedContacts;
          return CustomScrollView(
            slivers:[
              CupertinoSliverNavigationBar.search(
                largeTitle: Text(contactList!.title),
                automaticallyImplyLeading: automaticallyImplyLeading,
                searchField: const CupertinoSearchTextField(
                  suffixIcon: Icon(CupertinoIcons.mic_fill),
                  suffixMode: OverlayVisibilityMode.always,
                ),
              ),
              SliverList.list(
                children: [
                  const SizedBox(height: 20),
                  ...contacts!.keys.map(
                    (initial) => ContactListSection(lastInitial: initial, contacts: contacts[initial]!)
                  )
                ],
              )
            ]
          );
        })
    );
  }
}


class ContactListSection extends StatelessWidget {
  const ContactListSection({
    super.key,
    required this.lastInitial,
    required this.contacts,
  });

  final String lastInitial;
  final List<Contact> contacts;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 0),
      child: Column(
        children: [
          const SizedBox(height: 15),
          Align(
            alignment: AlignmentDirectional.bottomStart,
            child: Text(
              lastInitial,
              style: const TextStyle(
                color: CupertinoColors.systemGrey,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          CupertinoListSection(
            backgroundColor: CupertinoColors.systemBackground,
            dividerMargin: 0,
            additionalDividerMargin: 0,
            topMargin: 4,
            children: [
              for (final Contact contact in contacts)
                CupertinoListTile(
                  padding: const EdgeInsets.all(0),
                  title: Text(' ${contact.fname}  ${contact.lname}'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}


class ContactListDetail extends StatelessWidget{
  const ContactListDetail({super.key, required this.listId});
  final int listId;
  @override
  Widget build(BuildContext context){
    return _ContactsListsView(listId: listId, automaticallyImplyLeading: false);
  }
}


class ContactFormPage extends StatelessWidget{
  const ContactFormPage({super.key, this.initialGroupId});
  final int? initialGroupId;

  @override
  Widget build(BuildContext context){
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Contact Form'),
      ),
      child:  SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16.0), 
          child: ContactForm(initialGroupId: initialGroupId),
          ),
        ),
    );
  }
}

class ContactForm extends StatefulWidget{
  const ContactForm({super.key, this.initialGroupId});
  final int? initialGroupId;
  @override
  State<ContactForm> createState ()=> _ContactFormState();
}

class _ContactFormState extends State<ContactForm>{
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _middleNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();

  late int _selectedGroupId; 
  @override
  void initState(){
    super.initState();
    final lists = contactGroupsModel.lists;
    final hasInitial = 
      widget.initialGroupId != null &&
      lists.any((group) => group.id == widget.initialGroupId);
      _selectedGroupId = hasInitial ? widget.initialGroupId!
      : (lists.isNotEmpty ? lists.first.id : 0);
  }

  @override
  void dispose(){
    super.dispose();
    _firstNameController.dispose();
    _middleNameController.dispose();
    _lastNameController.dispose();
  }

  void _submitForm(){
    debugPrint("Submitting...");
    final isValid = _formKey.currentState?.validate() ?? false;
    debugPrint("Form: $isValid");
    if(!isValid) return;

    final middle = _middleNameController.text.trim();

    final created = contactGroupsModel.addContact(
      fname: _firstNameController.text,
      mname: middle.isEmpty ? null : middle, 
      lname: _lastNameController.text,
      targetGroupID: _selectedGroupId,
    );
    debugPrint("Added ${created.id}: ${created.fname} ${created.lname}");

    if(Navigator.of(context).canPop()){
      Navigator.of(context).pop();
    }
  }

  Future<void> _pickGroup(List<ContactGroup> groups) async{
    if(groups.isEmpty) return;
    final currentIndex = groups.indexWhere((g)=> g.id == _selectedGroupId);
    int tempIndex = currentIndex >= 0 ? currentIndex: 0;
    
    await showCupertinoModalPopup<void>(
      context: context, 
      builder: (popupContext){
        return Container(
          height: 250,
          color: CupertinoColors.systemBackground.resolveFrom(context),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    child: const Text('Cancel'), 
                    onPressed: ()=>Navigator.of(popupContext).pop()
                  ),
                  CupertinoButton(
                    child: const Text('Done'), 
                    onPressed: (){
                      setState(() {
                        _selectedGroupId = groups[tempIndex].id; 
                      });
                      Navigator.of(popupContext).pop();
                    },
                  ),
                ],
              ),
              Expanded(
                child: CupertinoPicker(
                  scrollController: FixedExtentScrollController(
                    initialItem: tempIndex,
                  ),
                  itemExtent: 36,
                  onSelectedItemChanged: (index){
                    tempIndex = index;
                  },
                  children:[
                    for(final group in groups)
                      Center(child: Text(group.label)),
                  ]
                ))
            ],
          ),
        );
      }
    );
  }

  @override
  Widget build(BuildContext context){
    return ValueListenableBuilder(
      valueListenable: contactGroupsModel.listsNotifier, 
      builder: (context, groups, _){
        ContactGroup? selectedGroup;
        for(final group in groups){
          if(group.id == _selectedGroupId){
            selectedGroup = group;
            break;
          }
        }
        selectedGroup ??= groups.isNotEmpty ? groups.first : null;
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        children: [
          CupertinoFormSection.insetGrouped(
            children: [
              CupertinoTextFormFieldRow(
                controller: _firstNameController,
                placeholder: 'First Name',
                validator: (String? value){
                  if(value==null || value.trim().isEmpty){
                    return 'Required Field';
                  }
                  return null;
                },
              ),
              CupertinoTextFormFieldRow(
                controller: _middleNameController,
                placeholder: 'Middle Name',
              ),
              CupertinoTextFormFieldRow(
                controller: _lastNameController,
                placeholder: 'Last Name',
                validator: (String? value){
                  if(value==null || value.trim().isEmpty){
                    return 'Required Field';
                  }
                  return null;
                },
              ),
              CupertinoListTile(
                title: const Text('Category'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      selectedGroup?.label ?? 'All iPhone',
                      style: const TextStyle(
                        color: Color.fromARGB(153, 255, 255, 255),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      CupertinoIcons.chevron_up_chevron_down,
                      size: 16,
                      color: CupertinoColors.tertiaryLabel,
                    ),
                  ],
                ),
                onTap: () => _pickGroup(groups),
              ),

            ]
          ),
          Padding(
            padding: const .symmetric(vertical: 16.0),
            child: ElevatedButton(
              onPressed: _submitForm,
            child: const Text('Submit')),  
          )
        ],
      ) 
    );
  });
  }
}
