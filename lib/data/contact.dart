class Contact {
  Contact({
    required this.id,
    required this.fname,
    this.mname,
    required this.lname,
    this.suffix,
  });
  final int id;
  final String fname;
  final String? mname;
  final String lname;
  final String? suffix; 
}

final johnContact = Contact(id: 0, fname: 'John', lname: 'Contact');
final janeContact = Contact(id: 1, fname: 'Jane', lname: 'Doe');
final kimContact = Contact(id: 2, fname: 'John', mname: 'Kim', lname: 'Contact');

final List<Contact> allContacts=[    
  johnContact,
  janeContact,
  kimContact,
];