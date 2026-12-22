import 'package:flutter/foundation.dart';
import 'package:rolodex/data/contact.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'dart:collection';


class ContactGroup {
  factory ContactGroup({
    required int id,
    required String label,
    bool permanent = false,
    String? title,
    List<Contact>? contacts,
  }){
    final contactsCopy = contacts ?? <Contact>[];
    _sortContacts(contactsCopy);
    return ContactGroup._internal(
      id : id,
      label: label,
      permanent : permanent,
      title: title,
      contacts : contactsCopy,
    );
  }
  ContactGroup._internal({
    required this.id,
    required this.label,
    this.permanent = false,
    String? title,
    List<Contact>? contacts,
  }) : title = title ?? label,
      _contacts = contacts ?? const <Contact>[];

  final int id;
  final bool permanent;
  final String label;
  final String title;
  final List<Contact> _contacts;

  List<Contact> get contacts => _contacts;

  AlphabetizedContactMap get alphabetizedContacts{
    final contactsMap = AlphabetizedContactMap();
    for (final contact in _contacts){
      final lastInitial = contact.lname[0].toUpperCase();
      if(contactsMap.containsKey(lastInitial)){
        contactsMap[lastInitial]!.add(contact);
      }else{
        contactsMap[lastInitial] = [contact];
      }
    }
    return contactsMap;
  }
}


typedef AlphabetizedContactMap = SplayTreeMap<String, List<Contact>>;

/// Sorts a list of [contacts] alphabetically by
/// last name, then first name, then middle name.
/// If names are identical, sorts by contact ID to ensure consistent ordering.
void _sortContacts(List<Contact> contacts) {
  contacts.sort((a, b) {
    final checklname = a.lname.compareTo(b.lname);
    if (checklname != 0) {
      return checklname;
    }
    final checkfname = a.fname.compareTo(b.fname);
    if (checkfname != 0) {
      return checkfname;
    }
    if (a.mname != null && b.mname != null) {
      final checkmname = a.mname!.compareTo(b.mname!);
      if (checkmname != 0) {
        return checkmname;
      }
    } else if (a.mname != null || b.mname != null) {
      return a.mname != null ? 1 : -1;
    }

    // If both contacts have the exact same name, order by first created.
    return a.id.compareTo(b.id);
  });
}

final allPhone = ContactGroup(
  id: 0,
  permanent: true,
  label: 'All iPhone',
  title: 'iPhone',
  contacts: allContacts.toList(),
);

final friends = ContactGroup(
  id: 1,
  label: 'Friends',
  contacts: allContacts.skip(3).take(1).toList(),
);

final work = ContactGroup(id: 2, label: 'Work');

List<ContactGroup> generateSeedData() {
  return [allPhone, friends, work];
}


//Manage State Changes
class ContactGroupsModel{
  ContactGroupsModel(): _listsNotifier = ValueNotifier(generateSeedData());
  final ValueNotifier<List<ContactGroup>> _listsNotifier;
  ValueNotifier<List<ContactGroup>> get listsNotifier => _listsNotifier;
  List<ContactGroup> get lists => _listsNotifier.value;

  int _nextId = allContacts.length;

  ContactGroup? findContactList(int id){
    for(final group in lists){
      if(group.id == id){
        return group;
      }
    }
    return null;
  }

  Contact addContact({
    required String fname,
    String? mname,
    required String lname,
    String? suffix,
    int targetGroupID = 0,
  }){
    final cleanedMname = (mname == null || mname.trim().isEmpty) ? null : mname.trim();
    final cleanedSuffix = (suffix == null || suffix.trim().isEmpty) ? null : suffix.trim();

    final newContact =Contact(
      id: _nextId++, 
      fname: fname.trim(),
      mname: cleanedMname, 
      lname: lname.trim(),
      suffix: cleanedSuffix,
    );
    allContacts.add(newContact);

    final updatedLists = lists.map((group){
      if(group.id == 0 || group.id == targetGroupID){
        final updatedContacts = List<Contact>.from(group.contacts)..add(newContact);
        _sortContacts(updatedContacts);
        return ContactGroup._internal(
          id: group.id, 
          label: group.label,
          permanent: group.permanent,
          title: group.title,
          contacts: updatedContacts,
          );
      }
      return group;
    }).toList();
    _listsNotifier.value = updatedLists;
    return newContact;
  }

  void dispose(){
    _listsNotifier.dispose();
  }

  void deleteContact(int contactId){
    allContacts.removeWhere((contact)=> contact.id == contactId);

    final upadatedLists = lists.map((group){
      final remaining = group.contacts
      .where((contact)=> contact.id != contactId)
      .toList();
      _sortContacts(remaining);
      return ContactGroup._internal(
        id: group.id, 
        label: group.label,
        permanent: group.permanent,
        title: group.title,
        contacts: remaining,  
      );
    }).toList();
    _listsNotifier.value =upadatedLists;
  }

Contact? updateContact({
  required int contactId,
  required String fname,
  String? mname,
  required String lname,
  String? suffix,
  required int targetGroupID,
}) {
  final contactIndex = allContacts.indexWhere(
    (contact) => contact.id == contactId,
  );

  if (contactIndex == -1) {
    debugPrint('Contact $contactId not found!');
    return null;
  }

  // Create an updated object, preserving the original ID.
  final updatedContact = Contact(
    id: contactId,
    fname: fname.trim(),
    mname: (mname == null || mname.trim().isEmpty)
        ? null
        : mname.trim(),
    lname: lname.trim(),
    suffix: (suffix == null || suffix.trim().isEmpty)
        ? null
        : suffix.trim(),
  );
  
  // Replace the existing contact in the master list.
  allContacts[contactIndex] = updatedContact;

  // Rebuild every group.
  final updatedLists = lists.map((group) {
    // Remove all occurrences of the old contact.
    final nextContacts = group.contacts
        .where((contact) => contact.id != contactId)
        .toList();

    // Add exactly one copy to All iPhone and the selected group.
    if (group.id == 0 || group.id == targetGroupID) {
      nextContacts.add(updatedContact);
    }

    _sortContacts(nextContacts);

    return ContactGroup._internal(
      id: group.id,
      label: group.label,
      permanent: group.permanent,
      title: group.title,
      contacts: nextContacts,
    );
  }).toList();

  // Notify all listening widgets.
  _listsNotifier.value = updatedLists;

  debugPrint('Contact updated: ID $contactId');
  debugPrint('Master list size: ${allContacts.length}');

  for (final group in updatedLists) {
    debugPrint(
      '${group.label}: ${group.contacts.map((c) => '${c.id}:${c.fname}').join(', ')}',
    );
  }

  return updatedContact;
}
}