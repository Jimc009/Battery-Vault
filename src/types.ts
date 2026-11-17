export interface ChargeEvent {
  id: string;
  date: string;
  action: 'charge' | 'use' | 'test_start' | 'test_finish' | 'replace' | 'warranty_check' | 'maintenance_check';
  notes: string;
  batteryLevel?: number;
}

export interface BatteryDevice {
  id: string;
  name: string;
  category: string;
  manufacturer: string;
  model: string;
  serialNumber: string;
  batteryType: string;
  capacity: number; // in mAh
  storageLocation: string;
  purchaseDate: string;
  purchasePrice?: number;
  warrantyExpiry?: string;
  notes: string;
  maxStorageInterval: number; // in days, recommended charging interval
  lastChargedDate: string;
  lastUsedDate: string;
  confidence: number; // 0 - 100
  risk: 'Low' | 'Medium' | 'High' | 'Critical';
  qrCode: string;
  nfcTag?: string;
  kitId: string | null;
  photoUrl: string;
  
  // Characterisation Test
  testStatus: 'none' | 'running' | 'completed';
  testStartTime: string | null;
  testHistory: Array<{
    startDate: string;
    endDate: string;
    daysSurvived: number;
    estimatedSelfDischarge: number;
    confidence: number;
  }>;

  // Assessment Wizard
  assessment: {
    approximateAge: string;
    previousHabits: string;
    currentCondition: string;
    storageLocation: string;
    batteryReplaced: string;
    confidenceScore: number;
    riskScore: number;
    suggestedInterval: number;
  } | null;

  chargeHistory: ChargeEvent[];
}

export interface CollectionKit {
  id: string;
  name: string;
  description: string;
  icon: string; // lucide icon name
  deviceIds: string[];
}

export interface CalendarEvent {
  id: string;
  title: string;
  date: string;
  type: 'charge' | 'test' | 'warranty' | 'maintenance';
  deviceId: string;
  deviceName: string;
  completed: boolean;
}

export interface CommunityRecord {
  manufacturer: string;
  model: string;
  batteryType: string;
  capacity: number;
  safeStorageDays: number;
  recIntervalDays: number;
  contributedCount: number;
}

export interface UserProfile {
  id: string;
  username: string;
  welcomeMessage: string;
  avatarUrl: string;
}
