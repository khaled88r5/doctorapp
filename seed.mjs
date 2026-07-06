import { initializeApp } from "firebase/app";
import { getFirestore, collection, doc, setDoc } from "firebase/firestore";

// Config from firebase_options.dart
const firebaseConfig = {
  apiKey: "AIzaSyCo09opWKJZIjuXGih7KiE-1EfA9jRzjVE",
  authDomain: "doctorapp-medconnect.firebaseapp.com",
  projectId: "doctorapp-medconnect",
  storageBucket: "doctorapp-medconnect.firebasestorage.app",
  messagingSenderId: "678642072547",
  appId: "1:678642072547:web:3a0cbd96f573fd4436bed6"
};

const app = initializeApp(firebaseConfig);
const db = getFirestore(app);

// Data to Seed
const user = {
  email: "khaled88r51@gmail.com",
  password: "password123",
  fullName: "Khaled Magde",
  createdAt: new Date().toISOString()
};

const doctors = [
  {
    id: '1',
    name: 'Dr. Sarah Wilson',
    specialty: 'Cardiologist',
    rating: 4.8,
    reviews: 124,
    imageUrl: 'assets/images/doctor1.png',
    location: 'Medical Center',
    about: 'Experienced cardiologist with over 10 years of practice.',
    availability: ['Mon', 'Wed', 'Fri'],
    timeSlots: ['09:00 AM', '10:00 AM', '11:00 AM', '02:00 PM', '03:00 PM'],
  },
  {
    id: '2',
    name: 'Dr. Michael Chen',
    specialty: 'Neurologist',
    rating: 4.9,
    reviews: 89,
    imageUrl: 'assets/images/doctor2.png',
    location: 'City Hospital',
    about: 'Specialist in treating disorders of the nervous system.',
    availability: ['Tue', 'Thu', 'Sat'],
    timeSlots: ['10:00 AM', '11:30 AM', '01:00 PM', '04:00 PM'],
  },
  {
    id: '3',
    name: 'Dr. Emily Davis',
    specialty: 'Dentist',
    rating: 4.7,
    reviews: 215,
    imageUrl: 'assets/images/doctor3.png',
    location: 'Dental Clinic',
    about: 'General and cosmetic dentistry for all ages.',
    availability: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
    timeSlots: ['08:00 AM', '09:00 AM', '10:00 AM', '02:00 PM', '04:00 PM'],
  },
  {
    id: '4',
    name: 'Dr. James Martinez',
    specialty: 'Ophthalmologist',
    rating: 4.6,
    reviews: 156,
    imageUrl: 'assets/images/doctor4.png',
    location: 'Vision Care Center',
    about: 'Expert in eye and vision care.',
    availability: ['Mon', 'Wed', 'Thu', 'Sat'],
    timeSlots: ['09:30 AM', '11:00 AM', '01:30 PM', '03:30 PM'],
  }
];

const prescriptions = [
  {
    id: '1',
    userEmail: 'khaled88r51@gmail.com',
    doctorName: 'Dr. Sarah Wilson',
    medicationName: 'Amoxicillin',
    dosage: '500mg',
    instructions: 'Take one pill three times a day after meals.',
    date: new Date().toISOString(),
    imageUrl: 'assets/images/prescription.png'
  },
  {
    id: '2',
    userEmail: 'khaled88r51@gmail.com',
    doctorName: 'Dr. Michael Chen',
    medicationName: 'Ibuprofen',
    dosage: '400mg',
    instructions: 'Take one pill every 6 hours as needed for pain.',
    date: new Date().toISOString()
  },
];

const appointments = [
  {
    id: 'appointment_1',
    userEmail: 'khaled88r51@gmail.com',
    doctorId: '1',
    doctorName: 'Dr. Sarah Wilson',
    doctorSpecialty: 'Cardiologist',
    date: new Date(Date.now() + 86400000).toISOString(),
    time: '10:00 AM',
    status: 'upcoming'
  },
  {
    id: 'appointment_2',
    userEmail: 'khaled88r51@gmail.com',
    doctorId: '3',
    doctorName: 'Dr. Emily Davis',
    doctorSpecialty: 'Dentist',
    date: new Date(Date.now() - 86400000 * 5).toISOString(),
    time: '02:00 PM',
    status: 'completed'
  },
  {
    id: 'appointment_3',
    userEmail: 'khaled88r51@gmail.com',
    doctorId: '2',
    doctorName: 'Dr. Michael Chen',
    doctorSpecialty: 'Neurologist',
    date: new Date(Date.now() - 86400000 * 2).toISOString(),
    time: '11:30 AM',
    status: 'canceled'
  }
];

async function seedData() {
  try {
    console.log("Seeding user...");
    await setDoc(doc(collection(db, "users"), user.email), user);
    
    console.log("Seeding doctors...");
    for (const d of doctors) {
      await setDoc(doc(collection(db, "doctors"), d.id), d);
    }
    
    console.log("Seeding prescriptions...");
    for (const p of prescriptions) {
      await setDoc(doc(collection(db, "prescriptions"), p.id), p);
    }
    
    console.log("Seeding appointments...");
    for (const a of appointments) {
      await setDoc(doc(collection(db, "appointments"), a.id), a);
    }
    
    console.log("Data pushed successfully! Restart app to see changes.");
    process.exit(0);
  } catch (error) {
    console.error("Error seeding data:", error);
    process.exit(1);
  }
}

seedData();
