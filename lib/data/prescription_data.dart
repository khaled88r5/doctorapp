import '../models/prescription.dart';

class PrescriptionData {
  static final List<Prescription> prescriptions = [
    // Eye prescriptions
    const Prescription(
      id: '1',
      title: 'Vision Correction Medication',
      date: 'March 2, 2023',
      doctor: 'Dr. Sarah Johnson',
      description:
          'Daily eye drops for glaucoma treatment. Take twice daily, morning and evening.',
      type: 'Eye',
      status: 'Active',
      prescription: 'Betaine 100mg - 1 tab BD\nDorszolamide 10 mg - 1 tab BD',
      userUid: 'khaled88r51@gmail.com',
      imageUrl: 'assets/images/prescription.png',
    ),
    const Prescription(
      id: '2',
      title: 'Dry Eye Treatment',
      date: 'April 10, 2023',
      doctor: 'Dr. David Lee',
      description:
          'Artificial tears for chronic dry eye syndrome. Use as needed throughout the day.',
      type: 'Eye',
      status: 'Active',
      prescription:
          'Hypromellose 0.3% - 1-2 drops QID\nCyclosporine 0.05% - 1 drop BD',
      userUid: 'khaled88r51@gmail.com',
    ),
    const Prescription(
      id: '3',
      title: 'Conjunctivitis Treatment',
      date: 'January 15, 2023',
      doctor: 'Dr. Jennifer Adams',
      description:
          'Antibiotic eye drops for bacterial conjunctivitis. Complete the full course.',
      type: 'Eye',
      status: 'Completed',
      prescription: 'Moxifloxacin 0.5% - 1 drop TID for 7 days',
      userUid: 'khaled88r51@gmail.com',
    ),

    // Dental prescriptions
    const Prescription(
      id: '4',
      title: 'Oral Antibiotics',
      date: 'February 28, 2023',
      doctor: 'Dr. Carlos Rivera',
      description: 'Post-dental surgery antibiotics. Take with food.',
      type: 'Dental',
      status: 'Active',
      prescription:
          'Amoxicillin 500mg - 1 tab TID\nMetronidazole 400mg - 1 tab BD',
      userUid: 'khaled88r51@gmail.com',
    ),
    const Prescription(
      id: '5',
      title: 'Dental Pain Management',
      date: 'March 20, 2023',
      doctor: 'Dr. Lisa Thompson',
      description:
          'For post-root canal pain management. Take as needed for pain.',
      type: 'Dental',
      status: 'Active',
      prescription:
          'Ibuprofen 600mg - 1 tab Q6H PRN\nAcetaminophen 500mg - 1-2 tabs Q6H PRN',
      userUid: 'khaled88r51@gmail.com',
    ),

    // Cardiac prescriptions
    const Prescription(
      id: '6',
      title: 'Heart Medication',
      date: 'March 15, 2023',
      doctor: 'Dr. John Smith',
      description: 'Blood pressure control medication.',
      type: 'Cardiac',
      status: 'Active',
      prescription: 'Amlodipine 5mg - 1 tab OD\nLosartan 50mg - 1 tab OD',
      userUid: 'khaled88r51@gmail.com',
    ),
    const Prescription(
      id: '7',
      title: 'Cholesterol Management',
      date: 'April 5, 2023',
      doctor: 'Dr. Maria Rodriguez',
      description: 'Statin therapy for high cholesterol. Take in the evening.',
      type: 'Cardiac',
      status: 'Active',
      prescription: 'Atorvastatin 20mg - 1 tab QHS',
      userUid: 'khaled88r51@gmail.com',
    ),

    // Neurological prescriptions
    const Prescription(
      id: '8',
      title: 'Migraine Prevention',
      date: 'February 10, 2023',
      doctor: 'Dr. Sofia Martinez',
      description: 'Preventive medication for chronic migraines. Take daily.',
      type: 'Neurological',
      status: 'Active',
      prescription: 'Topiramate 50mg - 1 tab BID\nPropranolol 40mg - 1 tab BID',
      userUid: 'khaled88r51@gmail.com',
    ),
    const Prescription(
      id: '9',
      title: 'Seizure Control',
      date: 'January 25, 2023',
      doctor: 'Dr. Michael Patel',
      description: 'Anti-epileptic medication. Do not stop abruptly.',
      type: 'Neurological',
      status: 'Active',
      prescription:
          'Levetiracetam 500mg - 1 tab BID\nLamotrigine 100mg - 1 tab BID',
      userUid: 'khaled88r51@gmail.com',
    ),

    // Respiratory prescriptions
    const Prescription(
      id: '10',
      title: 'Asthma Management',
      date: 'March 28, 2023',
      doctor: 'Dr. Emily Johnson',
      description: 'Maintenance and rescue inhalers for asthma control.',
      type: 'Respiratory',
      status: 'Active',
      prescription:
          'Fluticasone/Salmeterol 250/50mcg - 1 puff BID\nAlbuterol 90mcg - 1-2 puffs Q4-6H PRN',
      userUid: 'khaled88r51@gmail.com',
    ),

    // Dermatological prescriptions
    const Prescription(
      id: '11',
      title: 'Acne Treatment',
      date: 'April 15, 2023',
      doctor: 'Dr. Robert Kim',
      description: 'Topical and oral treatment for moderate acne.',
      type: 'Dermatological',
      status: 'Active',
      prescription:
          'Tretinoin 0.025% cream - Apply QHS\nDoxycycline 100mg - 1 tab BID',
      userUid: 'khaled88r51@gmail.com',
    ),
    const Prescription(
      id: '12',
      title: 'Eczema Treatment',
      date: 'February 5, 2023',
      doctor: 'Dr. Aisha Khan',
      description: 'For flare-ups of atopic dermatitis. Use as directed.',
      type: 'Dermatological',
      status: 'Active',
      prescription:
          'Triamcinolone 0.1% cream - Apply BID to affected areas\nCetirizine 10mg - 1 tab OD',
      userUid: 'khaled88r51@gmail.com',
    ),
  ];
}
