import { BatteryDevice, CollectionKit, CalendarEvent, CommunityRecord } from "./types";

export const CATEGORIES = [
  { value: "Drone", label: "Drone", icon: "Plane" },
  { value: "Drone Controller", label: "Drone Controller", icon: "Gamepad" },
  { value: "Camera", label: "Camera", icon: "Camera" },
  { value: "Camera Battery", label: "Camera Battery", icon: "Battery" },
  { value: "Headphones", label: "Headphones", icon: "Headphones" },
  { value: "Earbuds", label: "Earbuds", icon: "Earbuds" },
  { value: "Power Tool", label: "Power Tool", icon: "Wrench" },
  { value: "Power Tool Battery", label: "Power Tool Battery", icon: "Zap" },
  { value: "Torch", label: "Torch", icon: "Flashlight" },
  { value: "Emergency Equipment", label: "Emergency Equipment", icon: "ShieldAlert" },
  { value: "GPS", label: "GPS", icon: "Navigation" },
  { value: "Walkie Talkie", label: "Walkie Talkie", icon: "Radio" },
  { value: "Laptop", label: "Laptop", icon: "Laptop" },
  { value: "Tablet", label: "Tablet", icon: "Tablet" },
  { value: "Phone", label: "Phone", icon: "Smartphone" },
  { value: "Power Bank", label: "Power Bank", icon: "Pocket" },
  { value: "Game Controller", label: "Game Controller", icon: "Gamepad2" },
  { value: "RC Model", label: "RC Model", icon: "Truck" },
  { value: "Camping Equipment", label: "Camping Equipment", icon: "Tent" },
  { value: "Medical Equipment", label: "Medical Equipment", icon: "Activity" },
  { value: "Custom", label: "Custom", icon: "Settings" }
];

export const INITIAL_DEVICES: BatteryDevice[] = [
  {
    id: "dev-1",
    name: "DJI Mini Controller",
    category: "Drone Controller",
    manufacturer: "DJI",
    model: "RC-N1",
    serialNumber: "DJI-RCN1-8422-9X",
    batteryType: "LiPo",
    capacity: 5200,
    storageLocation: "Cabinet A, Top Shelf",
    purchaseDate: "2023-10-14",
    purchasePrice: 150,
    warrantyExpiry: "2024-10-14",
    notes: "Avoid leaving in car glovebox during hot weather.",
    maxStorageInterval: 30,
    lastChargedDate: "2026-06-19", // ~32 days ago relative to 2026-07-21
    lastUsedDate: "2026-06-20",
    confidence: 95,
    risk: "Critical",
    qrCode: "BV-QR-DEV-1",
    nfcTag: "BV-NFC-004A2",
    kitId: "kit-1",
    photoUrl: "https://images.unsplash.com/photo-1508614589041-895b88991e3e?auto=format&fit=crop&q=80&w=600",
    testStatus: "none",
    testStartTime: null,
    testHistory: [],
    assessment: null,
    chargeHistory: [
      { id: "e1-1", date: "2023-10-14", action: "replace", notes: "Device registered in database." },
      { id: "e1-2", date: "2026-06-19", action: "charge", notes: "Full charge cycle before summer storage." },
      { id: "e1-3", date: "2026-06-20", action: "use", notes: "Used for 45 minute flight session." }
    ]
  },
  {
    id: "dev-2",
    name: "DJI Mavic 3 Pro Battery",
    category: "Drone",
    manufacturer: "DJI",
    model: "BWX260",
    serialNumber: "DJI-M3P-9921-A",
    batteryType: "LiPo",
    capacity: 5000,
    storageLocation: "Cabinet A, Top Shelf",
    purchaseDate: "2023-10-14",
    purchasePrice: 199,
    warrantyExpiry: "2024-10-14",
    notes: "Charge to 50% storage state if idle more than 10 days.",
    maxStorageInterval: 14,
    lastChargedDate: "2026-06-23", // ~28 days ago, overdue for LiPo 14d limit
    lastUsedDate: "2026-06-24",
    confidence: 92,
    risk: "High",
    qrCode: "BV-QR-DEV-2",
    nfcTag: undefined,
    kitId: "kit-1",
    photoUrl: "https://images.unsplash.com/photo-1527977966376-1c8408f9f108?auto=format&fit=crop&q=80&w=600",
    testStatus: "none",
    testStartTime: null,
    testHistory: [],
    assessment: null,
    chargeHistory: [
      { id: "e2-1", date: "2023-10-14", action: "replace", notes: "Battery added as new asset." },
      { id: "e2-2", date: "2026-06-23", action: "charge", notes: "Charged to storage level." }
    ]
  },
  {
    id: "dev-3",
    name: "Makita Hammer Drill",
    category: "Power Tool Battery",
    manufacturer: "Makita",
    model: "BL1850B",
    serialNumber: "MAK-18V-5AH-44",
    batteryType: "Li-ion",
    capacity: 5000,
    storageLocation: "Workshop Chest B",
    purchaseDate: "2024-05-20",
    purchasePrice: 99,
    warrantyExpiry: "2026-05-20",
    notes: "LXT Series lithium-ion battery. Rugged casing.",
    maxStorageInterval: 60,
    lastChargedDate: "2026-05-15", // ~67 days ago (overdue)
    lastUsedDate: "2026-05-18",
    confidence: 98,
    risk: "Critical",
    qrCode: "BV-QR-DEV-3",
    nfcTag: "BV-NFC-MAK18",
    kitId: "kit-3",
    photoUrl: "https://images.unsplash.com/photo-1504148455328-c376907d081c?auto=format&fit=crop&q=80&w=600",
    testStatus: "none",
    testStartTime: null,
    testHistory: [],
    assessment: null,
    chargeHistory: [
      { id: "e3-1", date: "2024-05-20", action: "replace", notes: "Registered power tool battery pack." },
      { id: "e3-2", date: "2026-05-15", action: "charge", notes: "Fast charge on DC18RC." }
    ]
  },
  {
    id: "dev-4",
    name: "AirPods Pro",
    category: "Earbuds",
    manufacturer: "Apple",
    model: "A2084",
    serialNumber: "APP-H4GD3-X",
    batteryType: "Li-ion",
    capacity: 519,
    storageLocation: "Desk Drawer",
    purchaseDate: "2024-12-25",
    purchasePrice: 249,
    warrantyExpiry: "2025-12-25",
    notes: "Keep contacts clean of debris.",
    maxStorageInterval: 45,
    lastChargedDate: "2026-07-09", // 12 days ago
    lastUsedDate: "2026-07-20",
    confidence: 85,
    risk: "Medium",
    qrCode: "BV-QR-DEV-4",
    nfcTag: undefined,
    kitId: null,
    photoUrl: "https://images.unsplash.com/photo-1588449668338-d13417f16ecb?auto=format&fit=crop&q=80&w=600",
    testStatus: "none",
    testStartTime: null,
    testHistory: [],
    assessment: null,
    chargeHistory: [
      { id: "e4-1", date: "2024-12-25", action: "replace", notes: "Received as gift, added to app." }
    ]
  },
  {
    id: "dev-5",
    name: "Emergency Power Bank",
    category: "Power Bank",
    manufacturer: "Anker",
    model: "737 PowerCore 24K",
    serialNumber: "ANK-737-BB92",
    batteryType: "Li-ion",
    capacity: 24000,
    storageLocation: "Emergency Grab Bag",
    purchaseDate: "2025-01-10",
    purchasePrice: 149,
    warrantyExpiry: "2027-01-10",
    notes: "Excellent high-output power bank. Discharges 1-2% per month in standby.",
    maxStorageInterval: 120,
    lastChargedDate: "2026-07-16", // 5 days ago
    lastUsedDate: "2026-07-10",
    confidence: 90,
    risk: "Low",
    qrCode: "BV-QR-DEV-5",
    nfcTag: "BV-NFC-ANKER737",
    kitId: "kit-4",
    photoUrl: "https://images.unsplash.com/photo-1609592424109-dd9892f1b177?auto=format&fit=crop&q=80&w=600",
    testStatus: "none",
    testStartTime: null,
    testHistory: [],
    assessment: null,
    chargeHistory: [
      { id: "e5-1", date: "2025-01-10", action: "replace", notes: "Added to Emergency Kit." }
    ]
  },
  {
    id: "dev-6",
    name: "Camping Lantern",
    category: "Camping Equipment",
    manufacturer: "BioLite",
    model: "Alpenglow 500",
    serialNumber: "BIO-AG-500-Z",
    batteryType: "Li-ion",
    capacity: 6400,
    storageLocation: "Camping Storage Box",
    purchaseDate: "2025-06-05",
    purchasePrice: 79,
    warrantyExpiry: "2026-06-05",
    notes: "Features ambient color control. Retains charge extremely well.",
    maxStorageInterval: 90,
    lastChargedDate: "2026-07-18", // 3 days ago
    lastUsedDate: "2026-07-15",
    confidence: 99,
    risk: "Low",
    qrCode: "BV-QR-DEV-6",
    nfcTag: undefined,
    kitId: "kit-2",
    photoUrl: "https://images.unsplash.com/photo-1508873696983-2df519f0397e?auto=format&fit=crop&q=80&w=600",
    testStatus: "none",
    testStartTime: null,
    testHistory: [],
    assessment: null,
    chargeHistory: [
      { id: "e6-1", date: "2025-06-05", action: "replace", notes: "Initial setup." }
    ]
  }
];

export const INITIAL_KITS: CollectionKit[] = [
  {
    id: "kit-1",
    name: "Drone Kit",
    description: "Aerial mapping and cinematography gear.",
    icon: "Plane",
    deviceIds: ["dev-1", "dev-2"]
  },
  {
    id: "kit-2",
    name: "Camping Kit",
    description: "Off-grid weekend adventure essentials.",
    icon: "Tent",
    deviceIds: ["dev-6"]
  },
  {
    id: "kit-3",
    name: "Photography Kit",
    description: "Professional DSLR battery packs and speedlights.",
    icon: "Camera",
    deviceIds: ["dev-3"]
  },
  {
    id: "kit-4",
    name: "Emergency Grab Bag",
    description: "SHTF preparedness and emergency power supplies.",
    icon: "ShieldAlert",
    deviceIds: ["dev-5"]
  }
];

export const SHARED_DATABASE_PRESETS = [
  {
    name: "DJI Mini 4 Pro Controller",
    category: "Drone Controller",
    manufacturer: "DJI",
    model: "RC-2",
    batteryType: "Li-ion",
    capacity: 5200,
    maxStorageInterval: 30,
    storageLocation: "Drone Case",
    notes: "Automatic profiles recommend charging to 50-60% for long-term shelf storage.",
    confidence: 95,
  },
  {
    name: "AirPods Pro 2",
    category: "Earbuds",
    manufacturer: "Apple",
    model: "A2700",
    batteryType: "Li-ion",
    capacity: 523,
    maxStorageInterval: 45,
    storageLocation: "Office Desk",
    notes: "Lithium-ion cells degrade rapidly if left fully depleted for over 60 days.",
    confidence: 90,
  },
  {
    name: "Makita BL1850B",
    category: "Power Tool Battery",
    manufacturer: "Makita",
    model: "18V LXT",
    batteryType: "Li-ion",
    capacity: 5000,
    maxStorageInterval: 60,
    storageLocation: "Tool Shed Chest",
    notes: "Extremely rugged construction. Best stored in a cool place (~15°C) at 40% state.",
    confidence: 98,
  },
  {
    name: "Sony NP-FZ100",
    category: "Camera Battery",
    manufacturer: "Sony",
    model: "NP-FZ100",
    batteryType: "Li-ion",
    capacity: 2280,
    maxStorageInterval: 90,
    storageLocation: "Camera Bag Tray",
    notes: "High capacity mirrorless battery. Safe interval estimated by community at 90 days.",
    confidence: 95,
  }
];

export const COMMUNITY_DB: CommunityRecord[] = [
  { manufacturer: "DJI", model: "RC-N1", batteryType: "LiPo", capacity: 5200, safeStorageDays: 45, recIntervalDays: 30, contributedCount: 142 },
  { manufacturer: "Makita", model: "BL1850B", batteryType: "Li-ion", capacity: 5000, safeStorageDays: 90, recIntervalDays: 60, contributedCount: 512 },
  { manufacturer: "Sony", model: "NP-FZ100", batteryType: "Li-ion", capacity: 2280, safeStorageDays: 120, recIntervalDays: 90, contributedCount: 304 },
  { manufacturer: "Apple", model: "AirPods Pro", batteryType: "Li-ion", capacity: 519, safeStorageDays: 60, recIntervalDays: 45, contributedCount: 819 }
];
