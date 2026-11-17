import React, { useState, useEffect, useRef } from "react";
import { BatteryDevice, CollectionKit, CalendarEvent, UserProfile } from "./types";
import { 
  INITIAL_DEVICES, 
  INITIAL_KITS, 
  CATEGORIES, 
  SHARED_DATABASE_PRESETS,
  COMMUNITY_DB
} from "./mockData";

// Sub-components
import Dashboard from "./components/Dashboard";
import Collections from "./components/Collections";
import StatsView from "./components/StatsView";
import CalendarView from "./components/CalendarView";
import NfcQrManager from "./components/NfcQrManager";
import AssessmentWizard from "./components/AssessmentWizard";
import CharacterisationTest from "./components/CharacterisationTest";

// Icons
import { 
  LayoutDashboard, FolderKanban, BarChart3, Calendar as CalendarIcon, 
  Nfc, Settings, Plus, Moon, Sun, Upload, Download, 
  Smartphone, QrCode, AlertTriangle, CheckCircle, Info, Trash2, 
  PlusCircle, BookOpen, User, Lock, ExternalLink, RefreshCw, X, ShieldCheck,
  Edit
} from "lucide-react";

export default function App() {
  // Offline-first database emulation using localStorage
  const [devices, setDevices] = useState<BatteryDevice[]>(() => {
    const saved = localStorage.getItem("battery_vault_devices");
    return saved ? JSON.parse(saved) : INITIAL_DEVICES;
  });

  const [kits, setKits] = useState<CollectionKit[]>(() => {
    const saved = localStorage.getItem("battery_vault_kits");
    return saved ? JSON.parse(saved) : INITIAL_KITS;
  });

  const [selectedTab, setSelectedTab] = useState<'dashboard' | 'collections' | 'stats' | 'calendar' | 'tags' | 'settings'>('dashboard');
  const [selectedDeviceId, setSelectedDeviceId] = useState<string | null>(null);
  
  // Navigation stack / detail views
  const [showAddDevice, setShowAddDevice] = useState(false);
  const [activeWizardId, setActiveWizardId] = useState<string | null>(null);

  // Edit Device CRUD States
  const [isEditingDevice, setIsEditingDevice] = useState(false);
  const [editName, setEditName] = useState("");
  const [editCategory, setEditCategory] = useState("Drone");
  const [editManufacturer, setEditManufacturer] = useState("");
  const [editModel, setEditModel] = useState("");
  const [editSerialNumber, setEditSerialNumber] = useState("");
  const [editBatteryType, setEditBatteryType] = useState("Li-ion");
  const [editCapacity, setEditCapacity] = useState<number>(5000);
  const [editStorageLocation, setEditStorageLocation] = useState("");
  const [editMaxStorageInterval, setEditMaxStorageInterval] = useState<number>(30);
  const [editNotes, setEditNotes] = useState("");
  const [editKitId, setEditKitId] = useState<string | null>(null);
  const [editPhotoUrl, setEditPhotoUrl] = useState("");

  // Search & Filter
  const [searchQuery, setSearchQuery] = useState("");
  const [filterStatus, setFilterStatus] = useState<'all' | 'healthy' | 'attention' | 'overdue'>('all');

  // Scanner Simulator States
  const [scannerType, setScannerType] = useState<'barcode' | 'qr'>('barcode');
  const [isScanning, setIsScanning] = useState(false);
  const [profileSearchQuery, setProfileSearchQuery] = useState("");

  // Manual Entry Form States
  const [formName, setFormName] = useState("");
  const [formCategory, setFormCategory] = useState("Drone");
  const [formManufacturer, setFormManufacturer] = useState("");
  const [formModel, setFormModel] = useState("");
  const [formSerialNumber, setFormSerialNumber] = useState("");
  const [formBatteryType, setFormBatteryType] = useState("Li-ion");
  const [formCapacity, setFormCapacity] = useState<number>(5000);
  const [formStorageLocation, setFormStorageLocation] = useState("");
  const [formNotes, setFormNotes] = useState("");
  const [formMaxStorageInterval, setFormMaxStorageInterval] = useState<number>(30);
  const [formPurchaseDate, setFormPurchaseDate] = useState(new Date().toISOString().split('T')[0]);
  const [formPurchasePrice, setFormPurchasePrice] = useState<number | undefined>(undefined);
  const [formWarrantyExpiry, setFormWarrantyExpiry] = useState<string>("");
  const [formPhotoUrl, setFormPhotoUrl] = useState("https://images.unsplash.com/photo-1558244661-d248897f7bc4?auto=format&fit=crop&q=80&w=600");
  const [isAdvanced, setIsAdvanced] = useState(false);

  // App Global Config
  const [isDarkMode, setIsDarkMode] = useState<boolean>(() => {
    const saved = localStorage.getItem("battery_vault_theme");
    return saved === "dark" ? true : false;
  });
  const [sensitivity, setSensitivity] = useState<'conservative' | 'standard' | 'relaxed'>('standard');
  const [notificationsEnabled, setNotificationsEnabled] = useState(true);

  // User Profiles and Greetings (CRUD)
  const [profiles, setProfiles] = useState<UserProfile[]>(() => {
    const saved = localStorage.getItem("battery_vault_profiles");
    if (saved) {
      try {
        return JSON.parse(saved);
      } catch (e) {
        // ignore fallback
      }
    }
    return [
      {
        id: "prof-1",
        username: "Alex",
        welcomeMessage: "Good morning",
        avatarUrl: "https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&q=80&w=150"
      }
    ];
  });

  const [activeProfileId, setActiveProfileId] = useState<string>(() => {
    const saved = localStorage.getItem("battery_vault_active_profile_id");
    return saved || "prof-1";
  });

  const [showProfileModal, setShowProfileModal] = useState(false);

  // Profile forms state for Create/Update inside the modal
  const [editingProfileId, setEditingProfileId] = useState<string | null>(null);
  const [profileNameInput, setProfileNameInput] = useState("");
  const [profileWelcomeInput, setProfileWelcomeInput] = useState("");
  const [profileAvatarInput, setProfileAvatarInput] = useState("");
  const [isCreatingProfile, setIsCreatingProfile] = useState(false);

  // Toasts block
  const [toasts, setToasts] = useState<Array<{ id: string; message: string; type: 'success' | 'warning' | 'info' }>>([]);

  // Refs
  const fileInputRef = useRef<HTMLInputElement>(null);

  // Sync to localStorage
  useEffect(() => {
    localStorage.setItem("battery_vault_devices", JSON.stringify(devices));
  }, [devices]);

  useEffect(() => {
    localStorage.setItem("battery_vault_kits", JSON.stringify(kits));
  }, [kits]);

  useEffect(() => {
    localStorage.setItem("battery_vault_profiles", JSON.stringify(profiles));
  }, [profiles]);

  useEffect(() => {
    localStorage.setItem("battery_vault_active_profile_id", activeProfileId);
  }, [activeProfileId]);

  useEffect(() => {
    const root = window.document.documentElement;
    if (isDarkMode) {
      root.classList.add("dark");
      localStorage.setItem("battery_vault_theme", "dark");
    } else {
      root.classList.remove("dark");
      localStorage.setItem("battery_vault_theme", "light");
    }
  }, [isDarkMode]);

  // Toast Queue Actions
  const addToast = (message: string, type: 'success' | 'warning' | 'info' = 'success') => {
    const id = Date.now().toString();
    setToasts(prev => [...prev, { id, message, type }]);
    setTimeout(() => {
      setToasts(prev => prev.filter(t => t.id !== id));
    }, 4000);
  };

  // Quick Charge Device Action
  const handleQuickCharge = (deviceId: string) => {
    const today = new Date().toISOString().split('T')[0];
    setDevices(prev => prev.map(d => {
      if (d.id === deviceId) {
        addToast(`Registered "${d.name}" as charged today. Safe interval care-plan active.`, "success");
        return {
          ...d,
          lastChargedDate: today,
          risk: 'Low' as const,
          chargeHistory: [
            {
              id: 'charge-' + Date.now(),
              date: today,
              action: 'charge' as const,
              notes: 'Quick charge cycle recorded via device dashboard.'
            },
            ...(d.chargeHistory || [])
          ]
        };
      }
      return d;
    }));
  };

  // Used Today Device Action
  const handleMarkUsed = (deviceId: string) => {
    const today = new Date().toISOString().split('T')[0];
    setDevices(prev => prev.map(d => {
      if (d.id === deviceId) {
        addToast(`Registered "${d.name}" as used today. Check discharge status before next storage.`, "info");
        return {
          ...d,
          lastUsedDate: today,
          chargeHistory: [
            {
              id: 'use-' + Date.now(),
              date: today,
              action: 'use' as const,
              notes: 'Device marked as used today.'
            },
            ...(d.chargeHistory || [])
          ]
        };
      }
      return d;
    }));
  };

  // Replace Battery Action
  const handleReplaceBattery = (deviceId: string) => {
    const today = new Date().toISOString().split('T')[0];
    setDevices(prev => prev.map(d => {
      if (d.id === deviceId) {
        addToast(`Battery pack replaced for ${d.name}! Resetting cycle metrics.`, "success");
        return {
          ...d,
          confidence: 100,
          risk: 'Low' as const,
          chargeHistory: [
            {
              id: 'replace-' + Date.now(),
              date: today,
              action: 'replace' as const,
              notes: 'Replaced complete internal rechargeable cells. Restored baseline health.'
            },
            ...(d.chargeHistory || [])
          ]
        };
      }
      return d;
    }));
  };

  // Start Edit Device
  const handleStartEditDevice = (device: BatteryDevice) => {
    setEditName(device.name);
    setEditCategory(device.category);
    setEditManufacturer(device.manufacturer || "");
    setEditModel(device.model || "");
    setEditSerialNumber(device.serialNumber || "");
    setEditBatteryType(device.batteryType);
    setEditCapacity(device.capacity);
    setEditStorageLocation(device.storageLocation);
    setEditMaxStorageInterval(device.maxStorageInterval);
    setEditNotes(device.notes);
    setEditKitId(device.kitId);
    setEditPhotoUrl(device.photoUrl || "");
    setIsEditingDevice(true);
  };

  // Save Edit Device
  const handleEditDeviceSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!selectedDeviceId) return;
    setDevices(prev => prev.map(d => {
      if (d.id === selectedDeviceId) {
        return {
          ...d,
          name: editName,
          category: editCategory,
          manufacturer: editManufacturer || "Unknown",
          model: editModel || "Generic",
          serialNumber: editSerialNumber || "SN-" + Math.floor(Math.random() * 90000 + 10000),
          batteryType: editBatteryType,
          capacity: editCapacity,
          storageLocation: editStorageLocation || "Vault Box",
          maxStorageInterval: editMaxStorageInterval,
          notes: editNotes,
          photoUrl: editPhotoUrl || "https://images.unsplash.com/photo-1558244661-d248897f7bc4?auto=format&fit=crop&q=80&w=600",
          kitId: editKitId || null
        };
      }
      return d;
    }));
    setIsEditingDevice(false);
    addToast("Device hardware details updated successfully!", "success");
  };

  // Delete Device
  const handleDeleteDevice = (deviceId: string) => {
    setDevices(prev => prev.filter(d => d.id !== deviceId));
    setSelectedDeviceId(null);
    addToast("Device deleted and removed from the vault.", "warning");
  };

  // Kit operations
  const handleCreateKit = (name: string, description: string) => {
    const newKit: CollectionKit = {
      id: 'kit-' + Date.now(),
      name,
      description,
      icon: 'Folder',
      deviceIds: []
    };
    setKits(prev => [...prev, newKit]);
  };

  const handleDeleteKit = (kitId: string) => {
    setKits(prev => prev.filter(k => k.id !== kitId));
    setDevices(prev => prev.map(d => d.kitId === kitId ? { ...d, kitId: null } : d));
  };

  const handleChargeKit = (kitId: string) => {
    const today = new Date().toISOString().split('T')[0];
    // Charge all devices inside this kit
    setDevices(prev => prev.map(d => {
      if (d.kitId === kitId) {
        return {
          ...d,
          lastChargedDate: today,
          risk: 'Low' as const,
          chargeHistory: [
            {
              id: 'bulk-' + Date.now(),
              date: today,
              action: 'charge' as const,
              notes: `Bulk charge complete via Collection Kit care plan.`
            },
            ...(d.chargeHistory || [])
          ]
        };
      }
      return d;
    }));
  };

  const handleUpdateKit = (kitId: string, name: string, description: string) => {
    setKits(prev => prev.map(k => k.id === kitId ? { ...k, name, description } : k));
  };

  // Profile Preset loader
  const handleLoadPreset = (p: typeof SHARED_DATABASE_PRESETS[0]) => {
    setFormName(p.name);
    setFormCategory(p.category);
    setFormManufacturer(p.manufacturer);
    setFormModel(p.model);
    setFormBatteryType(p.batteryType);
    setFormCapacity(p.capacity);
    setFormMaxStorageInterval(p.maxStorageInterval);
    setFormStorageLocation(p.storageLocation);
    setFormNotes(p.notes);
    addToast(`Automatic specs loaded for ${p.name}!`, "info");
  };

  // Simulator barcode scanning process
  const triggerScanMock = (type: 'barcode' | 'qr') => {
    setScannerType(type);
    setIsScanning(true);
    setTimeout(() => {
      setIsScanning(false);
      // Auto pick a preset to showcase high-fidelity scanning profile auto-resolve
      const preset = SHARED_DATABASE_PRESETS[Math.floor(Math.random() * SHARED_DATABASE_PRESETS.length)];
      handleLoadPreset(preset);
      addToast(`Asset profile found for barcode: ${preset.manufacturer} ${preset.model}!`, "success");
    }, 2000);
  };

  // Create Device Form submit
  const handleAddDeviceSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!formName.trim()) return;

    const newDevice: BatteryDevice = {
      id: 'dev-' + Date.now(),
      name: formName,
      category: formCategory,
      manufacturer: formManufacturer || "Unknown",
      model: formModel || "Generic",
      serialNumber: formSerialNumber || "SN-" + Math.floor(Math.random() * 90000 + 10000),
      batteryType: formBatteryType,
      capacity: formCapacity,
      storageLocation: formStorageLocation || "Vault Box",
      purchaseDate: formPurchaseDate,
      purchasePrice: formPurchasePrice,
      warrantyExpiry: formWarrantyExpiry || undefined,
      notes: formNotes,
      maxStorageInterval: formMaxStorageInterval,
      lastChargedDate: formPurchaseDate,
      lastUsedDate: formPurchaseDate,
      confidence: 70, // Baseline estimated
      risk: 'Medium' as const,
      qrCode: 'BV-QR-' + Date.now(),
      kitId: null,
      photoUrl: formPhotoUrl,
      testStatus: "none",
      testStartTime: null,
      testHistory: [],
      assessment: null,
      chargeHistory: [
        {
          id: 'init-' + Date.now(),
          date: formPurchaseDate,
          action: 'replace',
          notes: 'Asset registered in database.'
        }
      ]
    };

    setDevices(prev => [newDevice, ...prev]);
    addToast(`"${formName}" registered successfully in Battery Vault!`, "success");
    
    // Reset Form
    setFormName("");
    setFormManufacturer("");
    setFormModel("");
    setFormSerialNumber("");
    setFormCapacity(5000);
    setFormStorageLocation("");
    setFormNotes("");
    setShowAddDevice(false);
  };

  // Export DB as JSON download (True SQLite file manual backup simulation!)
  const handleExportDatabase = () => {
    const payload = {
      version: "2.4.0-stable",
      exportedAt: new Date().toISOString(),
      devices,
      kits
    };
    const dataStr = "data:text/json;charset=utf-8," + encodeURIComponent(JSON.stringify(payload, null, 2));
    const downloadAnchor = document.createElement('a');
    downloadAnchor.setAttribute("href", dataStr);
    downloadAnchor.setAttribute("download", `battery_vault_sqlite_backup_${new Date().toISOString().split('T')[0]}.json`);
    document.body.appendChild(downloadAnchor);
    downloadAnchor.click();
    downloadAnchor.remove();
    addToast("Encrypted SQLite DB manual backup exported successfully!", "success");
  };

  // Import DB from JSON file
  const handleImportDatabase = (e: React.ChangeEvent<HTMLInputElement>) => {
    const fileReader = new FileReader();
    const files = e.target.files;
    if (!files || files.length === 0) return;

    fileReader.onload = (event) => {
      try {
        const parsed = JSON.parse(event.target?.result as string);
        if (parsed.devices && parsed.kits) {
          setDevices(parsed.devices);
          setKits(parsed.kits);
          addToast("Battery Vault SQLite database fully restored!", "success");
        } else {
          addToast("Invalid JSON backup structure. Import failed.", "warning");
        }
      } catch (err) {
        addToast("Error parsing database file.", "warning");
      }
    };
    fileReader.readAsText(files[0]);
  };

  // Profile CRUD handlers
  const handleSwitchProfile = (profileId: string) => {
    setActiveProfileId(profileId);
    const prof = profiles.find(p => p.id === profileId);
    if (prof) {
      addToast(`Switched operator profile to "${prof.username}"`, "success");
    }
  };

  const handleSaveProfile = (e: React.FormEvent) => {
    e.preventDefault();
    if (!profileNameInput.trim() || !profileWelcomeInput.trim()) {
      addToast("Username and Welcome Message are required.", "warning");
      return;
    }

    const avatar = profileAvatarInput.trim() || "https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&q=80&w=150";

    if (editingProfileId) {
      setProfiles(prev => prev.map(p => {
        if (p.id === editingProfileId) {
          return {
            ...p,
            username: profileNameInput.trim(),
            welcomeMessage: profileWelcomeInput.trim(),
            avatarUrl: avatar
          };
        }
        return p;
      }));
      addToast(`Updated operator profile "${profileNameInput.trim()}"`, "success");
      setEditingProfileId(null);
    } else {
      const newId = "prof-" + Date.now();
      const newProf: UserProfile = {
        id: newId,
        username: profileNameInput.trim(),
        welcomeMessage: profileWelcomeInput.trim(),
        avatarUrl: avatar
      };
      setProfiles(prev => [...prev, newProf]);
      setActiveProfileId(newId);
      addToast(`Created operator profile "${profileNameInput.trim()}"`, "success");
      setIsCreatingProfile(false);
    }

    // Reset inputs
    setProfileNameInput("");
    setProfileWelcomeInput("");
    setProfileAvatarInput("");
  };

  const handleDeleteProfile = (profileId: string, e: React.MouseEvent) => {
    e.stopPropagation();
    if (profiles.length <= 1) {
      addToast("You must keep at least one operator profile active.", "warning");
      return;
    }

    const profToDelete = profiles.find(p => p.id === profileId);
    const filtered = profiles.filter(p => p.id !== profileId);
    setProfiles(filtered);

    if (activeProfileId === profileId) {
      setActiveProfileId(filtered[0].id);
    }

    addToast(`Deleted profile "${profToDelete?.username || "Operator"}"`, "warning");
  };

  const handleStartEditProfile = (p: UserProfile, e: React.MouseEvent) => {
    e.stopPropagation();
    setEditingProfileId(p.id);
    setProfileNameInput(p.username);
    setProfileWelcomeInput(p.welcomeMessage);
    setProfileAvatarInput(p.avatarUrl);
    setIsCreatingProfile(false);
  };

  const handleStartCreateProfile = () => {
    setEditingProfileId(null);
    setProfileNameInput("");
    setProfileWelcomeInput("Welcome back");
    setProfileAvatarInput("https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&q=80&w=150");
    setIsCreatingProfile(true);
  };

  // Find active device for details view
  const activeDevice = devices.find(d => d.id === selectedDeviceId);

  // Find active profile
  const activeProfile = profiles.find(p => p.id === activeProfileId) || profiles[0] || {
    id: "prof-1",
    username: "Alex",
    welcomeMessage: "Good morning",
    avatarUrl: "https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&q=80&w=150"
  };

  return (
    <div className={isDarkMode ? "dark" : ""}>
      <div className="bg-[#faf9fd] dark:bg-gray-900 text-gray-900 dark:text-gray-100 min-h-screen pb-28 font-sans">
      
      {/* Toast popup alerts */}
      <div className="fixed top-20 right-6 z-50 space-y-3 pointer-events-none max-w-sm">
        {toasts.map(t => (
          <div 
            key={t.id} 
            className={`p-4 rounded-2xl shadow-lg border text-xs font-semibold flex items-center gap-3 animate-slide-in pointer-events-auto bg-white dark:bg-gray-800 ${
              t.type === 'success' 
                ? 'border-green-200 dark:border-green-900/40 text-green-700 dark:text-green-400' 
                : t.type === 'warning' 
                  ? 'border-orange-200 dark:border-orange-950 text-orange-700 dark:text-orange-400' 
                  : 'border-blue-100 text-blue-600 dark:border-blue-900'
            }`}
          >
            {t.type === 'success' ? (
              <CheckCircle className="h-5 w-5 text-[#006e2c] flex-shrink-0" />
            ) : t.type === 'warning' ? (
              <AlertTriangle className="h-5 w-5 text-orange-500 flex-shrink-0" />
            ) : (
              <Info className="h-5 w-5 text-blue-500 flex-shrink-0" />
            )}
            <div>{t.message}</div>
          </div>
        ))}
      </div>

      {/* Top App Bar */}
      <header className="fixed top-0 left-0 right-0 z-40 bg-[#faf9fd] dark:bg-gray-900 border-b border-gray-100 dark:border-gray-850 h-16 flex justify-between items-center px-4 md:px-8">
        <div className="flex items-center gap-3">
          <div className="w-9 h-9 bg-[#006e2c] text-white rounded-xl flex items-center justify-center font-bold text-sm tracking-wide shadow-sm shadow-[#006e2c]/20">
            BV
          </div>
          <h1 className="text-lg font-extrabold tracking-tight text-[#006e2c] dark:text-[#89fa9b]">
            Battery Vault
          </h1>
        </div>

        {/* Global info indicators */}
        <div className="flex items-center gap-3">
          <div className="hidden sm:flex items-center gap-1.5 px-3 py-1 bg-green-50 dark:bg-green-950/20 text-[#006e2c] dark:text-green-400 text-[10px] font-bold uppercase rounded-full border border-green-200 dark:border-green-900/30">
            <Lock className="h-3 w-3" /> Offline-First Secured
          </div>

          {/* Toggle dark mode */}
          <button 
            type="button" 
            onClick={() => setIsDarkMode(!isDarkMode)}
            className="p-2 hover:bg-gray-150 dark:hover:bg-gray-800 rounded-full transition-colors"
          >
            {isDarkMode ? <Sun className="h-5 w-5 text-yellow-400" /> : <Moon className="h-5 w-5 text-gray-700" />}
          </button>

          {/* Technologist Headshot */}
          <button 
            type="button"
            onClick={() => {
              setShowProfileModal(true);
            }}
            className="w-9 h-9 rounded-full overflow-hidden border border-gray-200 dark:border-gray-700 hover:scale-105 active:scale-95 transition-transform focus:outline-none focus:ring-2 focus:ring-[#006e2c] cursor-pointer"
            title="User Profiles & Welcome Settings"
          >
            <img 
              src={activeProfile.avatarUrl} 
              alt={`${activeProfile.username} Avatar`} 
              className="w-full h-full object-cover" 
            />
          </button>
        </div>
      </header>

      {/* Main Container */}
      <main className="max-w-7xl mx-auto px-4 md:px-8 pt-24 pb-20">
        
        {/* Router condition */}
        {showAddDevice ? (
          /* ADD DEVICE SCREEN */
          <div className="space-y-6">
            <div className="flex justify-between items-center border-b border-gray-200 dark:border-gray-800 pb-4">
              <div>
                <h2 className="text-xl font-extrabold text-gray-900 dark:text-white">Add New Device</h2>
                <p className="text-xs text-gray-500 dark:text-gray-400 mt-1">Automatic metadata parsing via scanner or standard manual wizard.</p>
              </div>
              <button 
                type="button"
                onClick={() => setShowAddDevice(false)}
                className="p-2 hover:bg-gray-100 dark:hover:bg-gray-800 rounded-full"
              >
                <X className="h-5 w-5" />
              </button>
            </div>

            {/* Quick Scanner Simulator (CameraX / ML Kit simulation) */}
            <div className="grid grid-cols-1 gap-6">
              
              {/* Camera view simulator */}
              <div className="bg-black text-white p-6 rounded-3xl relative h-80 overflow-hidden flex flex-col justify-between shadow-lg">
                <div className="absolute inset-0 bg-cover bg-center opacity-45" style={{ backgroundImage: "url('https://images.unsplash.com/photo-1581092160607-ee22621dd758?auto=format&fit=crop&q=80&w=600')" }}></div>
                
                <div className="z-10 flex justify-between items-start">
                  <span className="text-[10px] bg-red-600 px-2 py-0.5 rounded font-mono uppercase tracking-wider font-extrabold animate-pulse">
                    Live Feed
                  </span>
                  <span className="text-xs text-gray-300 font-medium">CameraX Interface</span>
                </div>

                {/* Viewfinder Target box with scanning laser */}
                <div className="z-10 w-44 h-28 border-2 border-[#89fa9b] rounded-xl mx-auto relative overflow-hidden flex items-center justify-center">
                  <div className="w-full h-0.5 bg-red-500 absolute left-0 animate-bounce" style={{ animationDuration: '3s' }} />
                  <span className="text-[9px] text-[#89fa9b] font-bold tracking-widest uppercase">Target Align</span>
                </div>

                <div className="z-10 flex gap-2 justify-center">
                  <button
                    type="button"
                    onClick={() => triggerScanMock('barcode')}
                    className="px-4 py-2 bg-white/10 hover:bg-white/20 text-white rounded-full text-xs font-semibold backdrop-blur-md"
                  >
                    Simulate Barcode Scan
                  </button>
                  <button
                    type="button"
                    onClick={() => triggerScanMock('qr')}
                    className="px-4 py-2 bg-white/10 hover:bg-white/20 text-white rounded-full text-xs font-semibold backdrop-blur-md"
                  >
                    Simulate QR Scan
                  </button>
                </div>
              </div>
            </div>

            {/* Manual Entry Form */}
            <form onSubmit={handleAddDeviceSubmit} className="bg-white dark:bg-gray-850 p-6 rounded-[28px] border border-gray-100 dark:border-gray-800 space-y-6">
              <h3 className="text-lg font-bold text-gray-900 dark:text-white">Manual Vault Entry Form</h3>

              {/* Basic Fields */}
              <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
                <div>
                  <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">Device Name*</label>
                  <input
                    type="text"
                    required
                    value={formName}
                    onChange={(e) => setFormName(e.target.value)}
                    placeholder="e.g. DJI Mavic 3 Battery"
                    className="w-full h-11 px-3 bg-gray-50 dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white focus:outline-none focus:ring-2 focus:ring-[#006e2c]"
                  />
                </div>
                <div>
                  <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">Category*</label>
                  <select
                    value={formCategory}
                    onChange={(e) => setFormCategory(e.target.value)}
                    className="w-full h-11 px-3 bg-gray-50 dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white focus:outline-none focus:ring-2 focus:ring-[#006e2c]"
                  >
                    {CATEGORIES.map(c => (
                      <option key={c.value} value={c.value}>{c.label}</option>
                    ))}
                  </select>
                </div>
                <div>
                  <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">Storage Location*</label>
                  <input
                    type="text"
                    required
                    value={formStorageLocation}
                    onChange={(e) => setFormStorageLocation(e.target.value)}
                    placeholder="e.g. Cabinet B, Top Tray"
                    className="w-full h-11 px-3 bg-gray-50 dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white focus:outline-none focus:ring-2 focus:ring-[#006e2c]"
                  />
                </div>
              </div>

              {/* Advanced Mode Toggle */}
              <div>
                <button
                  type="button"
                  onClick={() => setIsAdvanced(!isAdvanced)}
                  className="text-xs text-[#006e2c] dark:text-[#89fa9b] font-bold hover:underline flex items-center gap-1"
                >
                  {isAdvanced ? "Hide Advanced Spec Fields" : "Show Advanced Spec Fields"}
                </button>
              </div>

              {/* Advanced Fields */}
              {isAdvanced && (
                <div className="grid grid-cols-1 md:grid-cols-4 gap-6 p-5 bg-[#f4f3f7]/40 dark:bg-gray-800/40 rounded-2xl border border-gray-150 dark:border-gray-700/60 animate-fade-in">
                  <div>
                    <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">Manufacturer</label>
                    <input
                      type="text"
                      value={formManufacturer}
                      onChange={(e) => setFormManufacturer(e.target.value)}
                      placeholder="e.g. DJI"
                      className="w-full h-10 px-3 bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white focus:outline-none"
                    />
                  </div>
                  <div>
                    <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">Model Number</label>
                    <input
                      type="text"
                      value={formModel}
                      onChange={(e) => setFormModel(e.target.value)}
                      placeholder="e.g. BWX260"
                      className="w-full h-10 px-3 bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white"
                    />
                  </div>
                  <div>
                    <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">Battery Chemistry</label>
                    <select
                      value={formBatteryType}
                      onChange={(e) => setFormBatteryType(e.target.value)}
                      className="w-full h-10 px-3 bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white"
                    >
                      <option value="Li-ion">Li-ion (Lithium Ion)</option>
                      <option value="LiPo">LiPo (Lithium Polymer)</option>
                      <option value="NiMH">NiMH (Nickel Metal Hydride)</option>
                      <option value="Lead-Acid">Lead Acid</option>
                    </select>
                  </div>
                  <div>
                    <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">Battery Capacity (mAh)</label>
                    <input
                      type="number"
                      value={formCapacity}
                      onChange={(e) => setFormCapacity(parseInt(e.target.value))}
                      placeholder="5000"
                      className="w-full h-10 px-3 bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white"
                    />
                  </div>
                  <div>
                    <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">Max Storage Interval (Days)</label>
                    <input
                      type="number"
                      value={formMaxStorageInterval}
                      onChange={(e) => setFormMaxStorageInterval(parseInt(e.target.value))}
                      placeholder="30"
                      className="w-full h-10 px-3 bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white"
                    />
                  </div>
                  <div>
                    <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">Serial Number</label>
                    <input
                      type="text"
                      value={formSerialNumber}
                      onChange={(e) => setFormSerialNumber(e.target.value)}
                      placeholder="DJI-99120-X"
                      className="w-full h-10 px-3 bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white"
                    />
                  </div>
                  <div>
                    <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">Purchase Date</label>
                    <input
                      type="date"
                      value={formPurchaseDate}
                      onChange={(e) => setFormPurchaseDate(e.target.value)}
                      className="w-full h-10 px-3 bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white"
                    />
                  </div>
                  <div>
                    <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">Warranty Expiry Date</label>
                    <input
                      type="date"
                      value={formWarrantyExpiry}
                      onChange={(e) => setFormWarrantyExpiry(e.target.value)}
                      className="w-full h-10 px-3 bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white"
                    />
                  </div>
                </div>
              )}

              {/* Notes */}
              <div>
                <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">Vault Handling Notes (Optional)</label>
                <textarea
                  value={formNotes}
                  onChange={(e) => setFormNotes(e.target.value)}
                  placeholder="e.g. Always keep in cool dark storage cabinet..."
                  className="w-full h-20 p-3 bg-gray-50 dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white focus:outline-none resize-none"
                />
              </div>

              {/* Submit Buttons */}
              <div className="flex justify-end gap-3">
                <button
                  type="button"
                  onClick={() => setShowAddDevice(false)}
                  className="h-11 px-6 bg-gray-100 hover:bg-gray-200 text-gray-700 rounded-full text-xs font-semibold transition-colors"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  className="h-11 px-8 bg-[#006e2c] hover:opacity-90 text-white rounded-full text-xs font-semibold transition-opacity shadow-sm shadow-[#006e2c]/10"
                >
                  Register Device
                </button>
              </div>
            </form>
          </div>
        ) : activeDevice ? (
          isEditingDevice ? (
            /* DEVICE EDIT FORM SCREEN */
            <form onSubmit={handleEditDeviceSubmit} className="space-y-6">
              <div className="flex justify-between items-center border-b border-gray-200 dark:border-gray-800 pb-4">
                <button 
                  type="button"
                  onClick={() => setIsEditingDevice(false)}
                  className="text-xs font-bold text-[#006e2c] flex items-center gap-1 hover:underline text-left"
                >
                  ← Cancel Edit
                </button>
                <h2 className="text-base font-bold text-gray-900 dark:text-white">Edit "{activeDevice.name}" Specs</h2>
                <button
                  type="submit"
                  className="h-9 px-5 bg-[#006e2c] hover:opacity-90 text-white rounded-full text-xs font-semibold flex items-center justify-center shadow-sm"
                >
                  Save Changes
                </button>
              </div>

              <div className="bg-white dark:bg-gray-850 p-6 rounded-[28px] border border-gray-100 dark:border-gray-800 space-y-6">
                <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
                  <div>
                    <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">Device Name*</label>
                    <input
                      type="text"
                      required
                      value={editName}
                      onChange={(e) => setEditName(e.target.value)}
                      className="w-full h-11 px-3 bg-gray-50 dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white focus:outline-none focus:ring-2 focus:ring-[#006e2c]"
                    />
                  </div>
                  <div>
                    <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">Category*</label>
                    <select
                      value={editCategory}
                      onChange={(e) => setEditCategory(e.target.value)}
                      className="w-full h-11 px-3 bg-gray-50 dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white focus:outline-none focus:ring-2 focus:ring-[#006e2c]"
                    >
                      {CATEGORIES.map(c => (
                        <option key={c.value} value={c.value}>{c.label}</option>
                      ))}
                    </select>
                  </div>
                  <div>
                    <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">Storage Location*</label>
                    <input
                      type="text"
                      required
                      value={editStorageLocation}
                      onChange={(e) => setEditStorageLocation(e.target.value)}
                      className="w-full h-11 px-3 bg-gray-50 dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white focus:outline-none focus:ring-2 focus:ring-[#006e2c]"
                    />
                  </div>
                </div>

                <div className="grid grid-cols-1 md:grid-cols-4 gap-6 p-5 bg-[#f4f3f7]/40 dark:bg-gray-800/40 rounded-2xl border border-gray-150 dark:border-gray-700/60">
                  <div>
                    <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">Manufacturer</label>
                    <input
                      type="text"
                      value={editManufacturer}
                      onChange={(e) => setEditManufacturer(e.target.value)}
                      className="w-full h-10 px-3 bg-white dark:bg-gray-850 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white focus:outline-none"
                    />
                  </div>
                  <div>
                    <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">Model Number</label>
                    <input
                      type="text"
                      value={editModel}
                      onChange={(e) => setEditModel(e.target.value)}
                      className="w-full h-10 px-3 bg-white dark:bg-gray-850 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white focus:outline-none"
                    />
                  </div>
                  <div>
                    <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">Serial Number</label>
                    <input
                      type="text"
                      value={editSerialNumber}
                      onChange={(e) => setEditSerialNumber(e.target.value)}
                      className="w-full h-10 px-3 bg-white dark:bg-gray-850 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white focus:outline-none"
                    />
                  </div>
                  <div>
                    <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">Collection Kit Assignment</label>
                    <select
                      value={editKitId || ""}
                      onChange={(e) => setEditKitId(e.target.value || null)}
                      className="w-full h-10 px-3 bg-white dark:bg-gray-850 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white focus:outline-none focus:ring-2 focus:ring-[#006e2c]"
                    >
                      <option value="">No Kit (Unassigned)</option>
                      {kits.map(k => (
                        <option key={k.id} value={k.id}>{k.name}</option>
                      ))}
                    </select>
                  </div>
                </div>

                <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
                  <div>
                    <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">Battery Chemistry</label>
                    <select
                      value={editBatteryType}
                      onChange={(e) => setEditBatteryType(e.target.value)}
                      className="w-full h-11 px-3 bg-gray-50 dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white focus:outline-none focus:ring-2 focus:ring-[#006e2c]"
                    >
                      <option value="Li-ion">Lithium-Ion (Li-ion)</option>
                      <option value="LiPo">Lithium-Polymer (LiPo)</option>
                      <option value="NiMH">Nickel-Metal Hydride (NiMH)</option>
                      <option value="Lead Acid">Lead Acid</option>
                    </select>
                  </div>
                  <div>
                    <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">Capacity (mAh)*</label>
                    <input
                      type="number"
                      required
                      min={1}
                      value={editCapacity}
                      onChange={(e) => setEditCapacity(Number(e.target.value))}
                      className="w-full h-11 px-3 bg-gray-50 dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white focus:outline-none focus:ring-2 focus:ring-[#006e2c]"
                    />
                  </div>
                  <div>
                    <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">Max Storage Interval (Days)*</label>
                    <input
                      type="number"
                      required
                      min={1}
                      value={editMaxStorageInterval}
                      onChange={(e) => setEditMaxStorageInterval(Number(e.target.value))}
                      className="w-full h-11 px-3 bg-gray-50 dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white focus:outline-none focus:ring-2 focus:ring-[#006e2c]"
                    />
                  </div>
                </div>

                <div>
                  <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">Image URL</label>
                  <input
                    type="text"
                    value={editPhotoUrl}
                    onChange={(e) => setEditPhotoUrl(e.target.value)}
                    className="w-full h-11 px-3 bg-gray-50 dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white focus:outline-none focus:ring-2 focus:ring-[#006e2c]"
                  />
                </div>

                <div>
                  <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">Care Notes & Custom Instructions</label>
                  <textarea
                    value={editNotes}
                    onChange={(e) => setEditNotes(e.target.value)}
                    className="w-full h-24 p-3 bg-gray-50 dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white focus:outline-none focus:ring-2 focus:ring-[#006e2c] resize-none"
                  />
                </div>

                <div className="flex gap-2 justify-end pt-4">
                  <button
                    type="button"
                    onClick={() => setIsEditingDevice(false)}
                    className="h-11 px-6 bg-gray-100 hover:bg-gray-200 dark:bg-gray-800 dark:hover:bg-gray-700 text-gray-700 dark:text-gray-300 rounded-xl text-xs font-bold"
                  >
                    Cancel
                  </button>
                  <button
                    type="submit"
                    className="h-11 px-6 bg-[#006e2c] text-white rounded-xl text-xs font-bold hover:opacity-90"
                  >
                    Save Changes
                  </button>
                </div>
              </div>
            </form>
          ) : (
            /* DEVICE DETAILS SCREEN */
            <div className="space-y-6">
              <div className="flex justify-between items-center border-b border-gray-200 dark:border-gray-800 pb-4">
                <button 
                  type="button"
                  onClick={() => setSelectedDeviceId(null)}
                  className="text-xs font-bold text-[#006e2c] flex items-center gap-1 hover:underline text-left"
                >
                  ← Back to Fleet
                </button>
                <div className="flex gap-2">
                  <button 
                    type="button"
                    onClick={() => handleStartEditDevice(activeDevice)}
                    className="p-2 border border-gray-200 dark:border-gray-700 text-gray-600 dark:text-gray-300 rounded-full hover:bg-gray-100 dark:hover:bg-gray-800"
                    title="Edit Hardware Specs"
                  >
                    <Edit className="h-4 w-4" />
                  </button>
                  <button 
                    type="button"
                    onClick={() => handleDeleteDevice(activeDevice.id)}
                    className="p-2 border border-red-200 dark:border-red-900/30 text-red-500 rounded-full hover:bg-red-50"
                    title="Delete Asset"
                  >
                    <Trash2 className="h-4 w-4" />
                  </button>
                </div>
              </div>

            {/* Visual Header card */}
            <div className="relative w-full h-[320px] rounded-[28px] overflow-hidden shadow-md border border-gray-100 dark:border-gray-800 group">
              <div className="absolute inset-0 bg-gradient-to-t from-black/75 to-transparent z-10"></div>
              <img src={activeDevice.photoUrl} alt={activeDevice.name} className="w-full h-full object-cover transition-transform duration-700 group-hover:scale-105" />
              <div className="absolute bottom-0 left-0 p-6 z-20 text-white w-full flex flex-col md:flex-row md:items-end md:justify-between gap-4">
                <div>
                  <p className="text-xs font-bold text-[#89fa9b] tracking-wider uppercase font-mono">{activeDevice.manufacturer}</p>
                  <h2 className="text-2xl font-extrabold mt-1">{activeDevice.name}</h2>
                </div>
                <div className="flex-shrink-0">
                  <span className={`inline-flex items-center gap-1.5 text-xs font-extrabold uppercase px-4 py-2 rounded-xl border shadow-lg ${
                    activeDevice.risk === 'Critical' ? 'bg-red-600 text-white border-red-500 animate-pulse' :
                    activeDevice.risk === 'High' ? 'bg-orange-500 text-white border-orange-400' :
                    activeDevice.risk === 'Medium' ? 'bg-yellow-500 text-gray-900 border-yellow-400' :
                    'bg-[#006e2c] text-white border-green-600'
                  }`}>
                    <AlertTriangle className="h-4 w-4" /> Present State: {activeDevice.risk} Risk
                  </span>
                </div>
              </div>
            </div>

            {/* Present State Alert Banner */}
            <div className={`p-4 rounded-2xl border flex items-center justify-between gap-4 ${
              activeDevice.risk === 'Critical' ? 'bg-red-50 dark:bg-red-950/20 border-red-200 dark:border-red-900/30 text-red-800 dark:text-red-200' :
              activeDevice.risk === 'High' ? 'bg-orange-50 dark:bg-orange-950/20 border-orange-200 dark:border-orange-900/30 text-orange-800 dark:text-orange-200' :
              activeDevice.risk === 'Medium' ? 'bg-yellow-50 dark:bg-yellow-950/20 border-yellow-200 dark:border-yellow-900/30 text-yellow-850 dark:text-yellow-200' :
              'bg-green-50 dark:bg-green-950/20 border-green-200 dark:border-green-900/30 text-green-800 dark:text-green-200'
            }`}>
              <div className="flex items-center gap-3">
                <div className={`p-2 rounded-xl ${
                  activeDevice.risk === 'Critical' ? 'bg-red-500 text-white' :
                  activeDevice.risk === 'High' ? 'bg-orange-500 text-white' :
                  activeDevice.risk === 'Medium' ? 'bg-yellow-500 text-gray-900' :
                  'bg-green-600 text-white'
                }`}>
                  <AlertTriangle className="h-5 w-5" />
                </div>
                <div>
                  <h4 className="font-bold text-sm">Present State: {activeDevice.risk} Risk</h4>
                  <p className="text-xs opacity-90 mt-0.5">
                    {activeDevice.risk === 'Critical' && "This battery cell is overdue for recharge or requires immediate maintenance."}
                    {activeDevice.risk === 'High' && "Attention required. This device is close to its maximum storage interval."}
                    {activeDevice.risk === 'Medium' && "Health status is acceptable, but check maintenance logs for scheduled events."}
                    {activeDevice.risk === 'Low' && "Battery is fully charged or well within safe storage intervals."}
                  </p>
                </div>
              </div>
              <div className="text-right hidden sm:block">
                <span className="text-[10px] font-bold uppercase tracking-wider opacity-60">Vault Asset Status</span>
              </div>
            </div>

            {/* Assessment and test trigger block */}
            <div className="grid grid-cols-1 lg:grid-cols-12 gap-6">
              
              {/* Maintenance & Diagnostics routine */}
              <div className="lg:col-span-8 p-6 bg-white dark:bg-gray-850 rounded-[28px] border border-gray-150 dark:border-gray-800 flex flex-col justify-between">
                <div>
                  <h3 className="font-bold text-base text-gray-900 dark:text-white">Maintenance & Diagnostics</h3>
                  <p className="text-xs text-gray-500 dark:text-gray-400 mt-1">Run a guided diagnostic to check storage condition, log recharge events, and calibrate safe maintenance cycles.</p>
                </div>

                <div className="flex flex-col sm:flex-row gap-3 mt-6 pt-6 border-t border-gray-100 dark:border-gray-800">
                  <button
                    type="button"
                    onClick={() => setActiveWizardId(activeDevice.id)}
                    className="flex-1 h-11 bg-[#006e2c] hover:opacity-90 text-white rounded-xl text-xs font-bold flex items-center justify-center gap-1.5 shadow-sm"
                  >
                    <RefreshCw className="h-4 w-4" /> Launch Assessment Wizard
                  </button>
                </div>
              </div>

              {/* Device Specs Sidebar */}
              <div className="lg:col-span-4 space-y-4">
                <div className="p-5 bg-white dark:bg-gray-850 rounded-2xl border border-gray-150 dark:border-gray-800">
                  <span className="text-[10px] text-gray-400 uppercase font-bold tracking-wider">Model Variant</span>
                  <p className="font-extrabold text-sm text-gray-900 dark:text-white mt-1">{activeDevice.model || "Unknown model"}</p>
                </div>
                <div className="p-5 bg-white dark:bg-gray-850 rounded-2xl border border-gray-150 dark:border-gray-800">
                  <span className="text-[10px] text-gray-400 uppercase font-bold tracking-wider">Serial Number</span>
                  <p className="font-mono text-xs text-gray-900 dark:text-white mt-1 font-bold">{activeDevice.serialNumber || "No registered S/N"}</p>
                </div>
              </div>

            </div>

            {/* Assessment results or Active Test rendering */}
            {activeWizardId === activeDevice.id ? (
              <AssessmentWizard 
                device={activeDevice} 
                onComplete={(upd) => {
                  setDevices(prev => prev.map(d => d.id === upd.id ? upd : d));
                  setActiveWizardId(null);
                }} 
                onClose={() => setActiveWizardId(null)}
              />
            ) : (
              <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
                
                {/* Characterisation test panel */}
                <CharacterisationTest 
                  device={activeDevice}
                  onUpdate={(upd) => {
                    setDevices(prev => prev.map(d => d.id === upd.id ? upd : d));
                  }}
                  addToast={addToast}
                />

                {/* Specs mini-details */}
                <div className="bg-white dark:bg-gray-850 p-6 rounded-[28px] border border-gray-100 dark:border-gray-800 space-y-4">
                  <h3 className="font-bold text-sm text-gray-900 dark:text-white">Chemistry Metadata</h3>
                  <div className="grid grid-cols-2 gap-4 text-xs">
                    <div className="p-3 bg-gray-50 dark:bg-gray-800 rounded-xl">
                      <span className="text-[10px] text-gray-400 uppercase font-bold">Battery Chemistry</span>
                      <p className="font-bold text-gray-900 dark:text-white mt-1">{activeDevice.batteryType}</p>
                    </div>
                    <div className="p-3 bg-gray-50 dark:bg-gray-800 rounded-xl">
                      <span className="text-[10px] text-gray-400 uppercase font-bold">Capacity</span>
                      <p className="font-bold text-gray-900 dark:text-white mt-1">{activeDevice.capacity} mAh</p>
                    </div>
                    <div className="p-3 bg-gray-50 dark:bg-gray-800 rounded-xl col-span-2">
                      <span className="text-[10px] text-gray-400 uppercase font-bold">Storage Location</span>
                      <p className="font-bold text-gray-900 dark:text-white mt-1">{activeDevice.storageLocation}</p>
                    </div>
                  </div>
                </div>

              </div>
            )}

            {/* Timeline Events / Charge History */}
            <section className="bg-white dark:bg-gray-850 p-6 rounded-[28px] border border-gray-100 dark:border-gray-800 space-y-6">
              <h3 className="font-bold text-base text-gray-900 dark:text-white">Battery Care Passport Log</h3>
              
              <div className="relative pl-8 space-y-6 before:absolute before:left-3 before:top-2 before:bottom-2 before:w-[2px] before:bg-gray-100 dark:before:bg-gray-800">
                {activeDevice.chargeHistory.map(evt => (
                  <div key={evt.id} className="relative group">
                    {/* Circle icon */}
                    <span className="absolute -left-8 top-1 w-6 h-6 rounded-full bg-white dark:bg-gray-900 border-2 border-[#006e2c] flex items-center justify-center text-[10px] font-bold z-10">
                      ✓
                    </span>
                    <div>
                      <div className="flex justify-between items-center text-xs">
                        <span className="font-extrabold text-gray-900 dark:text-white capitalize">{evt.action.replace('_', ' ')}</span>
                        <span className="font-mono text-gray-400">{evt.date}</span>
                      </div>
                      <p className="text-xs text-gray-500 dark:text-gray-400 mt-1 leading-relaxed">{evt.notes}</p>
                    </div>
                  </div>
                ))}
              </div>
            </section>

            {/* Details page actions */}
            <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
              <button 
                type="button"
                onClick={() => handleQuickCharge(activeDevice.id)}
                className="col-span-2 py-4 bg-[#006e2c] text-white font-bold rounded-full shadow-md shadow-[#006e2c]/10 hover:opacity-90 flex items-center justify-center gap-1.5"
              >
                Mark Charged Today
              </button>
              <button 
                type="button"
                onClick={() => handleMarkUsed(activeDevice.id)}
                className="py-4 bg-[#efedf1] dark:bg-gray-800 hover:bg-gray-200 text-gray-800 dark:text-gray-200 font-bold rounded-full flex items-center justify-center gap-1.5"
              >
                Mark Used Today
              </button>
              <button 
                type="button"
                onClick={() => handleReplaceBattery(activeDevice.id)}
                className="py-4 bg-[#005bc0]/10 hover:bg-[#005bc0]/20 text-[#005bc0] font-bold rounded-full flex items-center justify-center gap-1.5"
              >
                Replace Cells
              </button>
            </div>
          </div>
          )
        ) : (
          /* TAB ROUTED CONTENTS */
          <>
            {selectedTab === 'dashboard' && (
              <Dashboard 
                devices={devices} 
                searchQuery={searchQuery}
                setSearchQuery={setSearchQuery}
                filterStatus={filterStatus}
                setFilterStatus={setFilterStatus}
                onSelectDevice={setSelectedDeviceId}
                onQuickCharge={handleQuickCharge}
                onLaunchAddDevice={() => setShowAddDevice(true)}
                onLaunchAssessment={(id) => {
                  setSelectedDeviceId(id);
                  setActiveWizardId(id);
                }}
                username={activeProfile.username}
                welcomeMessage={activeProfile.welcomeMessage}
              />
            )}

            {selectedTab === 'collections' && (
              <Collections 
                devices={devices}
                kits={kits}
                onCreateKit={handleCreateKit}
                onDeleteKit={handleDeleteKit}
                onChargeKit={handleChargeKit}
                onUpdateKit={handleUpdateKit}
                onSelectDevice={(id) => {
                  setSelectedDeviceId(id);
                  setActiveWizardId(null);
                  addToast("Opening device parameters...", "info");
                }}
                onUpdateDeviceKit={(devId, kitId) => {
                  setDevices(prev => prev.map(d => d.id === devId ? { ...d, kitId } : d));
                }}
                addToast={addToast}
              />
            )}

            {selectedTab === 'stats' && (
              <StatsView 
                devices={devices} 
                onSelectDevice={setSelectedDeviceId} 
              />
            )}

            {selectedTab === 'calendar' && (
              <CalendarView 
                devices={devices} 
                onSelectDevice={setSelectedDeviceId} 
                addToast={addToast} 
              />
            )}

            {selectedTab === 'tags' && (
              <NfcQrManager 
                devices={devices} 
                onQuickCharge={handleQuickCharge}
                onUpdateDevice={(upd) => {
                  setDevices(prev => prev.map(d => d.id === upd.id ? upd : d));
                }}
                onSelectDevice={setSelectedDeviceId}
                addToast={addToast}
              />
            )}

            {selectedTab === 'settings' && (
              /* SETTINGS SCREEN */
              <div className="space-y-6">
                <div>
                  <h2 className="text-2xl font-bold tracking-tight text-[#006e2c] dark:text-[#89fa9b] flex items-center gap-2">
                    <Settings className="h-7 w-7" /> Settings & Care Rules
                  </h2>
                  <p className="text-sm text-gray-500 dark:text-gray-400 mt-1">Configure global reminder sensitivity, encryption status, and manual vault backups.</p>
                </div>

                {/* Preference categories */}
                <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                  
                  {/* Database Actions */}
                  <div className="bg-white dark:bg-gray-850 p-6 rounded-3xl border border-gray-100 dark:border-gray-800 space-y-4">
                    <h3 className="font-bold text-sm text-gray-900 dark:text-white flex items-center gap-2">
                      <Download className="h-5 w-5 text-[#006e2c]" /> SQLite Manual Backups
                    </h3>
                    <p className="text-xs text-gray-500 dark:text-gray-400 leading-relaxed">
                      Download a fully self-contained backup file of your local vault database, or choose an existing backup file to restore your entire state.
                    </p>

                    <div className="grid grid-cols-2 gap-3 pt-2">
                      <button
                        type="button"
                        onClick={handleExportDatabase}
                        className="h-11 bg-[#efedf1] hover:bg-gray-200 dark:bg-gray-800 dark:hover:bg-gray-700 text-gray-800 dark:text-gray-200 text-xs font-bold rounded-full flex items-center justify-center gap-1.5"
                      >
                        <Download className="h-4 w-4" /> Export DB File
                      </button>
                      
                      <button
                        type="button"
                        onClick={() => fileInputRef.current?.click()}
                        className="h-11 bg-[#006e2c] hover:opacity-90 text-white text-xs font-bold rounded-full flex items-center justify-center gap-1.5"
                      >
                        <Upload className="h-4 w-4" /> Import DB File
                      </button>
                    </div>

                    <input 
                      type="file" 
                      ref={fileInputRef} 
                      onChange={handleImportDatabase} 
                      accept=".json" 
                      className="hidden" 
                    />
                  </div>

                  {/* Sensitivities */}
                  <div className="bg-white dark:bg-gray-850 p-6 rounded-3xl border border-gray-100 dark:border-gray-800 space-y-4">
                    <h3 className="font-bold text-sm text-gray-900 dark:text-white">Reminder Sensitivity</h3>
                    <p className="text-xs text-gray-500 dark:text-gray-400">
                      Choose how early you want to be reminded to recharge stored battery assets:
                    </p>
                    <div className="grid grid-cols-3 gap-2">
                      {(['conservative', 'standard', 'relaxed'] as const).map(s => (
                        <button
                          key={s}
                          type="button"
                          onClick={() => {
                            setSensitivity(s);
                            addToast(`Reminder sensitivity profile changed to ${s}.`, "info");
                          }}
                          className={`py-3 text-xs font-bold capitalize border rounded-xl transition-all ${
                            sensitivity === s
                              ? 'border-[#006e2c] bg-[#006e2c]/5 text-[#006e2c] dark:border-[#89fa9b] dark:text-[#89fa9b] dark:bg-[#006e2c]/20'
                              : 'border-gray-200 dark:border-gray-700 text-gray-500 hover:bg-gray-50 dark:hover:bg-gray-900'
                          }`}
                        >
                          {s}
                        </button>
                      ))}
                    </div>
                    {/* User-friendly explanations block */}
                    <div className="p-3 bg-gray-50 dark:bg-gray-800/60 rounded-xl border border-gray-150 dark:border-gray-700/60 text-xs">
                      {sensitivity === 'conservative' && (
                        <p className="text-gray-600 dark:text-gray-300 leading-normal">
                          🛡️ <strong className="text-[#006e2c] dark:text-green-400">Conservative Mode</strong> reminders are sent **very early** (with a 20% safety buffer). Recommended for expensive, industrial, or mission-critical drone and photography lithium-polymer packs where storage degradation must be absolutely avoided.
                        </p>
                      )}
                      {sensitivity === 'standard' && (
                        <p className="text-gray-600 dark:text-gray-300 leading-normal">
                          ✅ <strong className="text-[#006e2c] dark:text-[#89fa9b]">Standard Mode</strong> reminds you at the **recommended sweet-spot** (10% safety buffer). Best choice for balancing cell lifespans, storage duration, and minimizing charging cycle maintenance counts.
                        </p>
                      )}
                      {sensitivity === 'relaxed' && (
                        <p className="text-gray-600 dark:text-gray-300 leading-normal">
                          ⚠️ <strong className="text-orange-600 dark:text-orange-400">Relaxed Mode</strong> alerts you **just before critical depletion** (0% buffer). You will receive fewer reminders, but there is a higher risk of self-discharge cell damage if recharge is delayed.
                        </p>
                      )}
                    </div>
                  </div>

                  {/* Toggle theme */}
                  <div className="bg-white dark:bg-gray-850 p-6 rounded-3xl border border-gray-100 dark:border-gray-800 flex justify-between items-center">
                    <div>
                      <h4 className="font-bold text-xs text-gray-900 dark:text-white uppercase tracking-wider">Appearance mode</h4>
                      <p className="text-xs text-gray-500 mt-1">Switch between bright Material light mode and eyesafe dark mode.</p>
                    </div>
                    <button
                      type="button"
                      onClick={() => setIsDarkMode(!isDarkMode)}
                      className="h-10 px-5 bg-gray-50 dark:bg-gray-800 border border-gray-200 dark:border-gray-700 text-xs font-semibold rounded-xl dark:text-white"
                    >
                      {isDarkMode ? "Switch to Light" : "Switch to Dark"}
                    </button>
                  </div>

                  {/* Vault System details */}
                  <div className="bg-white dark:bg-gray-850 p-6 rounded-3xl border border-gray-100 dark:border-gray-800 space-y-2 text-xs">
                    <h4 className="font-bold text-xs text-gray-900 dark:text-white uppercase tracking-wider">Vault Core Metadata</h4>
                    <p className="text-gray-500">Local SQLite Room DB Emulator: **Active**</p>
                    <p className="text-gray-500">Android Build target compilation: **API level 29+**</p>
                    <p className="text-gray-500">Version: **2.4.0-stable**</p>
                  </div>

                </div>
              </div>
            )}
          </>
        )}

      </main>

      {/* Floating Action Button (Only on main dashboard) */}
      {!showAddDevice && !selectedDeviceId && (
        <button 
          onClick={() => setShowAddDevice(true)}
          className="fixed bottom-24 right-6 md:right-10 w-14 h-14 bg-[#006e2c] hover:opacity-90 text-white rounded-full shadow-lg flex items-center justify-center hover:scale-105 active:scale-95 transition-transform z-40"
          title="Add New Asset"
        >
          <Plus className="h-6 w-6" />
        </button>
      )}

      {/* Persistent Bottom Nav Rail */}
      <nav className="fixed bottom-0 left-0 right-0 z-40 bg-[#faf9fd] dark:bg-gray-900 border-t border-gray-100 dark:border-gray-850 h-16 flex justify-around items-center px-4">
        <button 
          onClick={() => { setSelectedTab('dashboard'); setSelectedDeviceId(null); setShowAddDevice(false); }}
          className={`flex flex-col items-center gap-1.5 transition-colors ${
            selectedTab === 'dashboard' ? 'text-[#006e2c] font-bold' : 'text-gray-400 hover:text-gray-600'
          }`}
        >
          <LayoutDashboard className="h-5 w-5" />
          <span className="text-[10px] tracking-wide">Home</span>
        </button>

        <button 
          onClick={() => { setSelectedTab('collections'); setSelectedDeviceId(null); setShowAddDevice(false); }}
          className={`flex flex-col items-center gap-1.5 transition-colors ${
            selectedTab === 'collections' ? 'text-[#006e2c] font-bold' : 'text-gray-400 hover:text-gray-600'
          }`}
        >
          <FolderKanban className="h-5 w-5" />
          <span className="text-[10px] tracking-wide">Kits</span>
        </button>

        <button 
          onClick={() => { setSelectedTab('stats'); setSelectedDeviceId(null); setShowAddDevice(false); }}
          className={`flex flex-col items-center gap-1.5 transition-colors ${
            selectedTab === 'stats' ? 'text-[#006e2c] font-bold' : 'text-gray-400 hover:text-gray-600'
          }`}
        >
          <BarChart3 className="h-5 w-5" />
          <span className="text-[10px] tracking-wide">Stats</span>
        </button>

        <button 
          onClick={() => { setSelectedTab('calendar'); setSelectedDeviceId(null); setShowAddDevice(false); }}
          className={`flex flex-col items-center gap-1.5 transition-colors ${
            selectedTab === 'calendar' ? 'text-[#006e2c] font-bold' : 'text-gray-400 hover:text-gray-600'
          }`}
        >
          <CalendarIcon className="h-5 w-5" />
          <span className="text-[10px] tracking-wide">Calendar</span>
        </button>

        <button 
          onClick={() => { setSelectedTab('tags'); setSelectedDeviceId(null); setShowAddDevice(false); }}
          className={`flex flex-col items-center gap-1.5 transition-colors ${
            selectedTab === 'tags' ? 'text-[#006e2c] font-bold' : 'text-gray-400 hover:text-gray-600'
          }`}
        >
          <Nfc className="h-5 w-5" />
          <span className="text-[10px] tracking-wide">Hardware</span>
        </button>

        <button 
          onClick={() => { setSelectedTab('settings'); setSelectedDeviceId(null); setShowAddDevice(false); }}
          className={`flex flex-col items-center gap-1.5 transition-colors ${
            selectedTab === 'settings' ? 'text-[#006e2c] font-bold' : 'text-gray-400 hover:text-gray-600'
          }`}
        >
          <Settings className="h-5 w-5" />
          <span className="text-[10px] tracking-wide">Settings</span>
        </button>
      </nav>

      {/* Dynamic Profile Management CRUD Modal */}
      {showProfileModal && (
        <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/60 backdrop-blur-sm animate-fade-in">
          <div className="bg-white dark:bg-gray-850 max-w-lg w-full rounded-[28px] border border-gray-100 dark:border-gray-800 p-6 space-y-6 shadow-2xl overflow-y-auto max-h-[85vh]">
            <div className="flex justify-between items-center border-b border-gray-100 dark:border-gray-800 pb-3">
              <div>
                <h3 className="font-bold text-lg text-gray-900 dark:text-white">Operator Profiles</h3>
                <p className="text-xs text-gray-500">Configure custom usernames, greetings & headshots.</p>
              </div>
              <button 
                type="button"
                onClick={() => {
                  setShowProfileModal(false);
                  setEditingProfileId(null);
                  setIsCreatingProfile(false);
                }}
                className="p-1.5 bg-gray-50 hover:bg-gray-100 dark:bg-gray-800 dark:hover:bg-gray-700 text-gray-500 hover:text-gray-700 dark:text-gray-400 dark:hover:text-white rounded-full transition-colors"
              >
                <X className="h-5 w-5" />
              </button>
            </div>

            {/* List and CRUD states */}
            {!editingProfileId && !isCreatingProfile ? (
              <div className="space-y-4">
                <div className="flex justify-between items-center">
                  <span className="text-[10px] font-bold uppercase tracking-wider text-gray-400">Registered Operators</span>
                  <button
                    type="button"
                    onClick={handleStartCreateProfile}
                    className="text-xs font-bold text-[#006e2c] dark:text-[#89fa9b] hover:underline"
                  >
                    + Add New Profile
                  </button>
                </div>

                <div className="space-y-3">
                  {profiles.map(p => {
                    const isActive = p.id === activeProfileId;
                    return (
                      <div
                        key={p.id}
                        onClick={() => handleSwitchProfile(p.id)}
                        className={`p-4 rounded-2xl border transition-all cursor-pointer flex justify-between items-center ${
                          isActive 
                            ? 'border-[#006e2c] bg-[#006e2c]/5 dark:border-[#89fa9b]/40 dark:bg-[#006e2c]/10' 
                            : 'border-gray-150 dark:border-gray-800 hover:bg-gray-50 dark:hover:bg-gray-800/40'
                        }`}
                      >
                        <div className="flex items-center gap-3">
                          <img src={p.avatarUrl} alt={p.username} className="w-11 h-11 rounded-full object-cover border border-gray-200 dark:border-gray-700" referrerPolicy="no-referrer" />
                          <div>
                            <div className="flex items-center gap-2">
                              <h4 className="font-bold text-sm text-gray-900 dark:text-white">{p.username}</h4>
                              {isActive && (
                                <span className="bg-green-100 text-[#006e2c] dark:bg-green-950/40 dark:text-[#89fa9b] text-[9px] font-extrabold uppercase px-1.5 py-0.5 rounded-md">
                                  Active
                                </span>
                              )}
                            </div>
                            <p className="text-[11px] text-gray-500 dark:text-gray-400 mt-0.5">Greeting: "{p.welcomeMessage}"</p>
                          </div>
                        </div>

                        <div className="flex items-center gap-2" onClick={(e) => e.stopPropagation()}>
                          <button
                            type="button"
                            onClick={(e) => handleStartEditProfile(p, e)}
                            className="p-1.5 text-gray-500 hover:text-[#006e2c] hover:bg-gray-100 dark:hover:bg-gray-800 rounded-lg transition-colors"
                            title="Edit Profile"
                          >
                            <Edit className="h-4 w-4" />
                          </button>
                          {profiles.length > 1 && (
                            <button
                              type="button"
                              onClick={(e) => handleDeleteProfile(p.id, e)}
                              className="p-1.5 text-red-400 hover:text-red-600 hover:bg-red-50 dark:hover:bg-red-950/20 rounded-lg transition-colors"
                              title="Delete Profile"
                            >
                              <Trash2 className="h-4 w-4" />
                            </button>
                          )}
                        </div>
                      </div>
                    );
                  })}
                </div>
              </div>
            ) : (
              /* CREATE / UPDATE FORM VIEW */
              <form onSubmit={handleSaveProfile} className="space-y-4">
                <h4 className="font-bold text-sm text-gray-900 dark:text-white">
                  {editingProfileId ? `Edit "${profileNameInput}" Profile` : "Create New Operator Profile"}
                </h4>

                <div className="space-y-3">
                  <div>
                    <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">Username*</label>
                    <input
                      type="text"
                      required
                      value={profileNameInput}
                      onChange={(e) => setProfileNameInput(e.target.value)}
                      placeholder="e.g. Sarah"
                      className="w-full h-10 px-3 bg-gray-50 dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white focus:outline-none focus:ring-2 focus:ring-[#006e2c]"
                    />
                  </div>

                  <div>
                    <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">Welcome Greeting Message*</label>
                    <input
                      type="text"
                      required
                      value={profileWelcomeInput}
                      onChange={(e) => setProfileWelcomeInput(e.target.value)}
                      placeholder="e.g. Good morning, systems ready"
                      className="w-full h-10 px-3 bg-gray-50 dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white focus:outline-none focus:ring-2 focus:ring-[#006e2c]"
                    />
                    <p className="text-[10px] text-gray-400 mt-1">This prefix precedes your username on the dashboard.</p>
                  </div>

                  <div>
                    <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">Avatar Image URL*</label>
                    <input
                      type="text"
                      required
                      value={profileAvatarInput}
                      onChange={(e) => setProfileAvatarInput(e.target.value)}
                      placeholder="Enter Unsplash URL"
                      className="w-full h-10 px-3 bg-gray-50 dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white focus:outline-none focus:ring-2 focus:ring-[#006e2c]"
                    />
                  </div>

                  {/* Quick Preset Avatars Picker */}
                  <div>
                    <span className="block text-[10px] font-bold text-gray-400 uppercase tracking-wider mb-2">Or Choose Preset Avatar</span>
                    <div className="grid grid-cols-4 gap-3">
                      {[
                        { name: "Technologist", url: "https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&q=80&w=150" },
                        { name: "Engineer", url: "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&q=80&w=150" },
                        { name: "Operator", url: "https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&q=80&w=150" },
                        { name: "Specialist", url: "https://images.unsplash.com/photo-1628157582853-a796fa650a6a?auto=format&fit=crop&q=80&w=150" }
                      ].map(preset => (
                        <button
                          key={preset.name}
                          type="button"
                          onClick={() => setProfileAvatarInput(preset.url)}
                          className={`p-1 rounded-xl border-2 transition-all overflow-hidden flex flex-col items-center gap-1 bg-gray-50 dark:bg-gray-800 ${
                            profileAvatarInput === preset.url 
                              ? 'border-[#006e2c] ring-2 ring-[#006e2c]/10' 
                              : 'border-transparent hover:border-gray-300'
                          }`}
                        >
                          <img src={preset.url} alt={preset.name} className="w-10 h-10 rounded-lg object-cover" referrerPolicy="no-referrer" />
                          <span className="text-[9px] font-bold text-gray-500 truncate w-full text-center">{preset.name}</span>
                        </button>
                      ))}
                    </div>
                  </div>
                </div>

                <div className="flex gap-2 justify-end pt-3 border-t border-gray-100 dark:border-gray-800 mt-4">
                  <button
                    type="button"
                    onClick={() => {
                      setEditingProfileId(null);
                      setIsCreatingProfile(false);
                    }}
                    className="h-9 px-4 bg-gray-100 hover:bg-gray-200 dark:bg-gray-800 dark:hover:bg-gray-700 text-gray-700 dark:text-gray-300 rounded-xl text-xs font-semibold"
                  >
                    Cancel
                  </button>
                  <button
                    type="submit"
                    className="h-9 px-5 bg-[#006e2c] hover:opacity-90 text-white rounded-xl text-xs font-bold"
                  >
                    {editingProfileId ? "Save Profile" : "Create Profile"}
                  </button>
                </div>
              </form>
            )}

            {!editingProfileId && !isCreatingProfile && (
              <div className="flex justify-end pt-3 border-t border-gray-100 dark:border-gray-800">
                <button
                  type="button"
                  onClick={() => setShowProfileModal(false)}
                  className="h-9 px-5 bg-gray-100 hover:bg-gray-200 dark:bg-gray-800 dark:hover:bg-gray-700 text-gray-700 dark:text-gray-300 rounded-xl text-xs font-bold"
                >
                  Close
                </button>
              </div>
            )}
          </div>
        </div>
      )}

      </div>
    </div>
  );
}
