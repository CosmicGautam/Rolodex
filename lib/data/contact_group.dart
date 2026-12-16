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


//Manage State CHanges
class ContactGroupsModel{
  ContactGroupsModel(): _listsNotifier = ValueNotifier(generateSeedData());
  final ValueNotifier<List<ContactGroup>> _listsNotifier;
  ValueNotifier<List<ContactGroup>> get listsNotifier => _listsNotifier;
  List<ContactGroup> get lists => _listsNotifier.value;
  ContactGroup findContactList(int id){
    return lists[id];
  }
  void dispose(){
    _listsNotifier.dispose();
  }
} 


