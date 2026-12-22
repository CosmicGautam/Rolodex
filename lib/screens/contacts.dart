import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rolodex/data/contact_group.dart';
import 'package:rolodex/main.dart';
import 'package:rolodex/data/contact.dart';
import 'package:rolodex/screens/adaptive_layout.dart';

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
                    (initial) => ContactListSection(
                      lastInitial: initial, 
                      contacts: contacts[initial]!,
                      listId: listId,
                    )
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
    required this.listId,
  });

  final String lastInitial;
  final List<Contact> contacts;
  final int listId;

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
                  title: Text(
                    [
                      contact.fname,
                      if(contact.mname != null && contact.mname!.trim().isNotEmpty)
                        contact.mname!.trim(),
                      contact.lname,
                      if(contact.suffix != null && contact.suffix!.trim().isNotEmpty)
                        "\t\t\t---\t ${contact.suffix}",
                    ].join(' ')
                  ),
                  onTap: () {
                    debugPrint(
                      'Opening contact ID: ${contact.id}, Group ID: $listId',
                    );
                    Navigator.of(context).push(
                      CupertinoPageRoute<void>(
                        builder: (context) => ContactDetailPage(
                          contactId: contact.id,
                          listId: listId,
                        ),
                        
                      ),
                    );
                  },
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

class ContactDelete extends StatefulWidget{
  const ContactDelete({super.key, this.listID});
  final int? listID;

  @override
  State<ContactDelete> createState ()=> _ContactDeleteState();
}

class _ContactDeleteState extends State<ContactDelete>{
  
  // void _confirmDelete(Contact contact){
  //   showCupertinoDialog<void>(
  //   context: context, 
  //   builder: (BuildContext dialogContext)=> 
  //   CupertinoAlertDialog(
  //     title: const Text('Delete Contact'),
  //     content: Text('Delete ${contact.fname} ${contact.lname}?'),
  //     actions: <CupertinoDialogAction>[
  //       CupertinoDialogAction(
  //         isDefaultAction: true,
  //         onPressed: () {
  //           Navigator.of(dialogContext).pop();
  //           },
  //         child: const Text('Cancel'),
  //       ),
  //       CupertinoDialogAction(
  //         isDestructiveAction: true,
  //         onPressed: (){
  //           contactGroupsModel.deleteContact(contact.id);
  //           Navigator.of(dialogContext).pop();
  //         },
  //         child: const Text('Delete'),
  //       )
  //     ]
  //   ));
  // }

  @override 
  Widget build(BuildContext context){
    final targetId = widget.listID ?? 0;
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Delete Contact'),
      ),
      child: SafeArea(
        child: ValueListenableBuilder<List<ContactGroup>>(
          valueListenable: contactGroupsModel.listsNotifier, 
          builder: (context, groups, _){
            ContactGroup? group;
            for(final g in groups){
              if(g.id == targetId){
                group = g;
                break;
              }
            }
            final contacts = group?.contacts ?? const <Contact>[];
            if(contacts.isEmpty){
              return const Center(child: Text('No contacts in this list'));
            }
            return ListView.builder(
              itemCount: contacts.length,
              itemBuilder: (context, index){
                final contact = contacts[index];
              return _buildDismissibleContactTile(context, contact);
              // return CupertinoListTile(title: Text(fullName),
              //   trailing: CupertinoButton(
              //     onPressed: ()=> _confirmDelete(contact),
              //     child: const Icon(
              //       CupertinoIcons.delete,
              //       color: CupertinoColors.destructiveRed,
              //     ), 
              //     ),
              // );
              }
            );
          }
        )    
      ),
    );
  }

  Widget _buildDismissibleContactTile(BuildContext context, Contact contact){
    final String cSuffix = contact.suffix ?? ' ';
    final targetId = widget.listID ?? 0;

    final fullName = contact.mname == null
    ? '${contact.fname} ${contact.lname} \t\t\t $cSuffix '
    : '${contact.fname} ${contact.mname} ${contact.lname} \t\t\t $cSuffix';

    return Dismissible(
      key: ValueKey<int>(contact.id), 
      //Edit Swipe: startToEnd
      background: Container(
        color: CupertinoColors.activeBlue,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(
          CupertinoIcons.pencil,
          color: CupertinoColors.white,
        ),
      ),
      //Delete Swipe: endToStart
      secondaryBackground: Container(
        color: CupertinoColors.destructiveRed,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(
          CupertinoIcons.delete,
          color: CupertinoColors.white,
        ),
      ),

      confirmDismiss: (direction) async{
        if (direction == DismissDirection.endToStart){

        bool shouldDelete= false;
        await showCupertinoDialog<void>(
          context: context, 
          builder: (dialogContext) => CupertinoAlertDialog(
            title: const Text('Delete Contact'),
            content: Text("Delete $fullName" ),
            actions: [
              CupertinoDialogAction(
                isDefaultAction: true,
                onPressed: (){
                  shouldDelete = false;
                  Navigator.of(dialogContext).pop();
                },
                child: const Text('Cancel')
              ),
              CupertinoDialogAction(
                isDestructiveAction: true,
                onPressed: (){
                  shouldDelete = true;
                  Navigator.of(dialogContext).pop();
                },
                child: const Text('Delete')
              ),
            ],
          ),
        );
        return shouldDelete;
        } else if(direction == DismissDirection.startToEnd){
          Navigator.of(context).push(
            CupertinoPageRoute<void>(
              builder: (context)=> ContactFormPage(
                initialContact: contact,
                initialGroupId: targetId,
              )
            )
          );
        }
        return null;
      },
      onDismissed: (direction){
        contactGroupsModel.deleteContact(contact.id);
      },
      child: CupertinoListTile(title: Text(fullName),
      onTap: (){
        Navigator.of(context).push(
          CupertinoPageRoute<void>(
            builder: (context) => ContactDetailPage(
              // listId: listId,
              contactId: contact.id,
            ),
          )
        );
      },
      )
    );
  }

}


class ContactFormPage extends StatelessWidget{
  const ContactFormPage({super.key, this.initialGroupId, this.initialContact});
  final Contact? initialContact;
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
          child: ContactForm(initialGroupId: initialGroupId, initialContact: initialContact,),
          ),
        ),
    );
  }
}

class ContactForm extends StatefulWidget{
  const ContactForm({super.key, this.initialGroupId, this.initialContact});
  final int? initialGroupId;
  final Contact? initialContact;
  @override
  State<ContactForm> createState ()=> _ContactFormState();
}

class _ContactFormState extends State<ContactForm>{
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _middleNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _suffixController= TextEditingController();

  late int _selectedGroupId; 
  @override
  void initState(){
      debugPrint(
        'Form initialized with contact ID: '
        '${widget.initialContact?.id}, '
        'Group ID: ${widget.initialGroupId}',
      );
    super.initState();
    final contact = widget.initialContact;
    final lists = contactGroupsModel.lists;
    final hasInitial = 
      widget.initialGroupId != null &&
      lists.any((group) => group.id == widget.initialGroupId);
      _selectedGroupId = hasInitial ? widget.initialGroupId!
      : (lists.isNotEmpty ? lists.first.id : 0);

      //Populate fields during edit
    if (contact != null){
      _firstNameController.text = contact.fname;
      _middleNameController.text = contact.mname ?? '';
      _lastNameController.text = contact.lname;
      _suffixController.text = contact.suffix ?? '';
    }


    int? resolveGroupId;
    final requestedGroupId = widget.initialGroupId;
    //Find group
    if(requestedGroupId!= null && lists.any((group)=> group.id == requestedGroupId)){
      resolveGroupId = requestedGroupId;
    }
    //If no valid group
    if(resolveGroupId == null && contact != null){
      for(final group in lists){
        if(group.id== 0 && group.contacts.any((c)=> c.id == contact.id)){
          resolveGroupId = group.id;
          break;
        }
      }
    }
    //Contact not in a custom group
    if(resolveGroupId == null && contact!=null){
      final allContatcsGroup = lists.where(
        (group)=> group.id == 0 &&
        group.contacts.any((c)=> c.id == contact.id),
      );
      if(allContatcsGroup.isNotEmpty){
        resolveGroupId = 0;
      }
    }
    //Final fallback
    _selectedGroupId = resolveGroupId ??
      (lists.isNotEmpty ? lists.first.id : 0);
  }

  @override
  void dispose(){
    super.dispose();
    _firstNameController.dispose();
    _middleNameController.dispose();
    _lastNameController.dispose();
    _suffixController.dispose();
  }

  void _submitForm(){
    debugPrint("Submitting...");
    final isValid = _formKey.currentState?.validate() ?? false;
    debugPrint("Form: $isValid");
    if(!isValid) return;

    final middle = _middleNameController.text.trim();
    final suff = _suffixController.text.trim();
    final existingContact = widget.initialContact;
    if(existingContact != null){
      final updated = contactGroupsModel.updateContact(
      contactId: existingContact.id,
      fname: _firstNameController.text,
      mname: middle.isEmpty ? null : middle, 
      lname: _lastNameController.text,
      suffix: suff.isEmpty ? null : suff,
      targetGroupID: _selectedGroupId,
    );
    if( updated != null){
      debugPrint("Updated ${updated.id}: ${updated.fname} ${updated.lname}");
    }
    }else{
    final created = contactGroupsModel.addContact(
      fname: _firstNameController.text,
      mname: middle.isEmpty ? null : middle, 
      lname: _lastNameController.text,
      suffix: suff.isEmpty ? null : suff,
      targetGroupID: _selectedGroupId,
    );
    debugPrint("Added ${created.id}: ${created.fname} ${created.lname}");
    }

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
              CupertinoTextFormFieldRow(
                controller: _suffixController,
                placeholder: 'Suffix',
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
