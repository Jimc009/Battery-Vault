import React, { useState, useEffect, useRef } from "react";
import { BatteryDevice, CollectionKit } from "../types";
import { Plus, CheckCircle, AlertTriangle, ShieldCheck, Flame, Trash2, Folder, Plane, Tent, Camera, ShieldAlert, Edit } from "lucide-react";

interface CollectionsProps {
  devices: BatteryDevice[];
  kits: CollectionKit[];
  onCreateKit: (name: string, description: string) => void;
  onDeleteKit: (kitId: string) => void;
  onChargeKit: (kitId: string) => void;
  onUpdateKit: (kitId: string, name: string, description: string) => void;
  onSelectDevice: (deviceId: string) => void;
  onUpdateDeviceKit: (deviceId: string, kitId: string | null) => void;
  addToast: (msg: string, type: 'success' | 'warning' | 'info') => void;
}

export default function Collections({ devices, kits, onCreateKit, onDeleteKit, onChargeKit, onUpdateKit, onSelectDevice, onUpdateDeviceKit, addToast }: CollectionsProps) {
  const [showAddForm, setShowAddForm] = useState(false);
  const [kitName, setKitName] = useState("");
  const [kitDesc, setKitDescription] = useState("");

  const [activeKitId, setActiveKitId] = useState<string | null>(null);
  const kitDetailRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    if (activeKitId && kitDetailRef.current) {
      setTimeout(() => {
        kitDetailRef.current?.scrollIntoView({ behavior: "smooth", block: "start" });
      }, 80);
    }
  }, [activeKitId]);

  // Kit editing state
  const [isEditingKit, setIsEditingKit] = useState(false);
  const [editKitName, setEditKitName] = useState("");
  const [editKitDescription, setEditKitDescription] = useState("");

  const handleCreate = (e: React.FormEvent) => {
    e.preventDefault();
    if (!kitName.trim()) return;

    onCreateKit(kitName, kitDesc);
    setKitName("");
    setKitDescription("");
    setShowAddForm(false);
    addToast(`New Kit "${kitName}" created successfully!`, "success");
  };

  const getKitIcon = (iconName: string) => {
    switch (iconName) {
      case 'Plane': return <Plane className="h-6 w-6 text-[#006e2c]" />;
      case 'Tent': return <Tent className="h-6 w-6 text-[#006e2c]" />;
      case 'Camera': return <Camera className="h-6 w-6 text-[#006e2c]" />;
      case 'ShieldAlert': return <ShieldAlert className="h-6 w-6 text-[#006e2c]" />;
      default: return <Folder className="h-6 w-6 text-[#006e2c]" />;
    }
  };

  const getKitStats = (kit: CollectionKit) => {
    const kitDevices = devices.filter(d => d.kitId === kit.id);
    const total = kitDevices.length;
    const healthy = kitDevices.filter(d => d.risk === 'Low' || d.risk === 'Medium').length;
    const chargeNeeded = kitDevices.filter(d => d.risk === 'High' || d.risk === 'Critical').length;
    
    const readyPercent = total > 0 ? Math.round((healthy / total) * 100) : 100;
    
    return { total, healthy, chargeNeeded, readyPercent, kitDevices };
  };

  return (
    <div className="space-y-6">
      {/* Header bar */}
      <div className="flex justify-between items-center py-2">
        <div>
          <h2 className="text-2xl font-bold tracking-tight text-gray-900 dark:text-white">Kits & Collections</h2>
          <p className="text-sm text-gray-500 dark:text-gray-400">Assemble devices into mission-critical kits and track overall ready indexes.</p>
        </div>
        <button
          type="button"
          onClick={() => setShowAddForm(!showAddForm)}
          className="h-10 px-5 bg-[#006e2c] hover:opacity-90 transition-opacity text-white rounded-full text-xs font-semibold flex items-center gap-1 shadow-sm"
        >
          <Plus className="h-4 w-4" /> Create New Kit
        </button>
      </div>

      {/* Add Kit Form */}
      {showAddForm && (
        <form onSubmit={handleCreate} className="bg-white dark:bg-gray-850 p-5 rounded-3xl border border-gray-150 dark:border-gray-800 space-y-4 max-w-md">
          <h3 className="font-bold text-sm text-gray-900 dark:text-white">Assemble New Kit</h3>
          <div className="space-y-3">
            <div>
              <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">Kit Name</label>
              <input
                type="text"
                required
                value={kitName}
                onChange={(e) => setKitName(e.target.value)}
                placeholder="e.g. Photography Kit, Camping Gear"
                className="w-full h-10 px-3 bg-gray-50 dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white focus:outline-none focus:ring-2 focus:ring-[#006e2c]"
              />
            </div>
            <div>
              <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">Description (Optional)</label>
              <textarea
                value={kitDesc}
                onChange={(e) => setKitDescription(e.target.value)}
                placeholder="Describe this kit's deployment target..."
                className="w-full h-16 p-3 bg-gray-50 dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white focus:outline-none focus:ring-2 focus:ring-[#006e2c] resize-none"
              />
            </div>
            <div className="flex gap-2 justify-end">
              <button
                type="button"
                onClick={() => setShowAddForm(false)}
                className="h-9 px-4 bg-gray-100 hover:bg-gray-200 text-gray-700 rounded-xl text-xs font-semibold"
              >
                Cancel
              </button>
              <button
                type="submit"
                className="h-9 px-4 bg-[#006e2c] hover:opacity-90 text-white rounded-xl text-xs font-semibold"
              >
                Create
              </button>
            </div>
          </div>
        </form>
      )}

      {/* Grid of Kits */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
        {kits.map(kit => {
          const { total, healthy, chargeNeeded, readyPercent } = getKitStats(kit);
          const isActive = activeKitId === kit.id;

          return (
            <div
              key={kit.id}
              onClick={() => setActiveKitId(isActive ? null : kit.id)}
              className={`bg-white dark:bg-gray-850 p-6 rounded-[28px] border transition-all cursor-pointer group hover:shadow-md ${
                isActive 
                  ? 'border-[#006e2c] ring-2 ring-[#006e2c]/10' 
                  : 'border-gray-100 dark:border-gray-800'
              }`}
            >
              {/* Top Icons */}
              <div className="flex justify-between items-start mb-6">
                <div className="w-12 h-12 rounded-2xl bg-[#006e2c]/5 dark:bg-[#006e2c]/10 flex items-center justify-center">
                  {getKitIcon(kit.icon)}
                </div>

                {/* Progress Ring representation */}
                <div className="relative w-12 h-12 flex items-center justify-center">
                  <svg className="w-full h-full transform -rotate-90">
                    <circle className="text-gray-100 dark:text-gray-800" cx="24" cy="24" r="20" fill="transparent" stroke="currentColor" strokeWidth="4" />
                    <circle 
                      className={readyPercent < 50 ? 'text-red-500' : 'text-[#006e2c]'} 
                      cx="24" 
                      cy="24" 
                      r="20" 
                      fill="transparent" 
                      stroke="currentColor" 
                      strokeWidth="4" 
                      strokeDasharray="125.6" 
                      strokeDashoffset={125.6 - (125.6 * readyPercent) / 100} 
                      strokeLinecap="round"
                    />
                  </svg>
                  <span className={`absolute text-[10px] font-bold ${readyPercent < 50 ? 'text-red-500' : 'text-[#006e2c]'}`}>
                    {readyPercent}%
                  </span>
                </div>
              </div>

              {/* Title & info */}
              <div>
                <h3 className="font-bold text-base text-gray-900 dark:text-white group-hover:text-[#006e2c] transition-colors">
                  {kit.name}
                </h3>
                <p className="text-xs text-gray-500 dark:text-gray-400 mt-1 leading-normal">
                  {kit.description || "Custom kit compilation."}
                </p>

                <div className="mt-4 flex justify-between items-center text-[11px] font-bold text-gray-400">
                  <span>{total} items total</span>
                  {chargeNeeded > 0 ? (
                    <span className="text-red-500 flex items-center gap-0.5">
                      <AlertTriangle className="h-3.5 w-3.5" /> {chargeNeeded} depleted
                    </span>
                  ) : (
                    <span className="text-[#006e2c] flex items-center gap-0.5">
                      <CheckCircle className="h-3.5 w-3.5" /> All ready
                    </span>
                  )}
                </div>

                {/* Clear Click Indicator */}
                <div className="mt-4 pt-3 border-t border-gray-100 dark:border-gray-800/60 flex justify-center text-xs font-bold text-[#006e2c] dark:text-[#89fa9b] group-hover:underline">
                  {isActive ? "Collapse Kit Inventory ↑" : "View Kit Inventory ↓"}
                </div>
              </div>
            </div>
          );
        })}
      </div>

      {/* Expanded Kit Device view */}
      {activeKitId && (
        <div ref={kitDetailRef} className="bg-[#f4f3f7]/50 dark:bg-gray-800/40 p-6 rounded-3xl border border-gray-150 dark:border-gray-800 space-y-4">
          {(() => {
            const kit = kits.find(k => k.id === activeKitId);
            if (!kit) return null;
            const { kitDevices, readyPercent, chargeNeeded } = getKitStats(kit);

             return (
              <>
                {isEditingKit ? (
                  <form onSubmit={(e) => {
                    e.preventDefault();
                    if (!editKitName.trim()) return;
                    onUpdateKit(kit.id, editKitName, editKitDescription);
                    setIsEditingKit(false);
                    addToast(`Kit info for "${editKitName}" updated successfully!`, "success");
                  }} className="space-y-4 border-b border-gray-200 dark:border-gray-700 pb-4">
                    <div className="flex justify-between items-center">
                      <h3 className="font-bold text-base text-gray-900 dark:text-white">Edit "{kit.name}" Details</h3>
                      <div className="flex gap-2">
                        <button
                          type="button"
                          onClick={() => setIsEditingKit(false)}
                          className="h-8 px-3 bg-gray-100 dark:bg-gray-800 hover:bg-gray-200 text-gray-700 dark:text-gray-300 rounded-lg text-xs font-semibold"
                        >
                          Cancel
                        </button>
                        <button
                          type="submit"
                          className="h-8 px-4 bg-[#006e2c] text-white rounded-lg text-xs font-bold hover:opacity-90"
                        >
                          Save Info
                        </button>
                      </div>
                    </div>
                    <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                      <div>
                        <label className="block text-[10px] font-semibold text-gray-500 mb-1 uppercase tracking-wider">Kit Title</label>
                        <input
                          type="text"
                          required
                          value={editKitName}
                          onChange={(e) => setEditKitName(e.target.value)}
                          className="w-full h-10 px-3 bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white focus:outline-none"
                        />
                      </div>
                      <div>
                        <label className="block text-[10px] font-semibold text-gray-500 mb-1 uppercase tracking-wider">Description</label>
                        <input
                          type="text"
                          value={editKitDescription}
                          onChange={(e) => setEditKitDescription(e.target.value)}
                          className="w-full h-10 px-3 bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white focus:outline-none"
                        />
                      </div>
                    </div>
                  </form>
                ) : (
                  <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 border-b border-gray-200 dark:border-gray-700 pb-4">
                    <div>
                      <h3 className="font-bold text-lg text-gray-900 dark:text-white">{kit.name} Contents</h3>
                      <p className="text-xs text-gray-500 dark:text-gray-400 mt-0.5">{kit.description || "No description set."} • Deployment Readiness is {readyPercent}%</p>
                    </div>
                    <div className="flex gap-2">
                      <button
                        type="button"
                        onClick={() => {
                          setEditKitName(kit.name);
                          setEditKitDescription(kit.description || "");
                          setIsEditingKit(true);
                        }}
                        className="h-10 px-3 border border-gray-200 dark:border-gray-700 rounded-full flex items-center justify-center hover:bg-gray-100 dark:hover:bg-gray-850 text-gray-600 dark:text-gray-300 transition-colors"
                        title="Edit Kit Specifications"
                      >
                        <Edit className="h-4 w-4" />
                      </button>
                      <button
                        type="button"
                        onClick={() => {
                          onChargeKit(kit.id);
                          addToast(`Charged entire kit: "${kit.name}" registered as fully charged today!`, "success");
                        }}
                        className="h-10 px-5 bg-[#006e2c] hover:opacity-90 text-white rounded-full text-xs font-semibold flex items-center gap-1 shadow-sm"
                      >
                        <CheckCircle className="h-4 w-4" /> Bulk Charge Entire Kit
                      </button>
                      <button
                        type="button"
                        onClick={() => {
                          onDeleteKit(kit.id);
                          setActiveKitId(null);
                          addToast(`Kit "${kit.name}" deleted. Devices remain inside vault.`, "warning");
                        }}
                        className="h-10 w-10 border border-gray-200 dark:border-gray-700 rounded-full flex items-center justify-center hover:bg-red-50 text-red-500 transition-colors"
                        title="Delete Kit"
                      >
                        <Trash2 className="h-4 w-4" />
                      </button>
                    </div>
                  </div>
                )}

                {/* Device Quick Assignment & Membership Control */}
                <div className="bg-gray-100/50 dark:bg-gray-900/30 p-4 rounded-2xl border border-gray-150 dark:border-gray-800/60 flex flex-col sm:flex-row items-center justify-between gap-3">
                  <div>
                    <h4 className="text-xs font-bold text-gray-950 dark:text-gray-200">Kit Membership Management</h4>
                    <p className="text-[10px] text-gray-500">Quickly assign, reassign, or transfer battery assets in and out of this kit.</p>
                  </div>
                  <div className="w-full sm:w-auto flex items-center gap-2">
                    <select
                      className="h-9 px-3 bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl text-xs dark:text-white focus:outline-none focus:ring-2 focus:ring-[#006e2c] w-full sm:w-64"
                      onChange={(e) => {
                        const devId = e.target.value;
                        if (devId) {
                          onUpdateDeviceKit(devId, kit.id);
                          addToast(`Assigned device to "${kit.name}" successfully!`, "success");
                          e.target.value = ""; // reset dropdown
                        }
                      }}
                      defaultValue=""
                    >
                      <option value="" disabled>+ Add or Transfer device to kit...</option>
                      {devices.filter(d => d.kitId !== kit.id).map(d => (
                        <option key={d.id} value={d.id}>
                          {d.name} ({d.manufacturer} {d.model}) {d.kitId ? `[Transfer from other Kit]` : ""}
                        </option>
                      ))}
                    </select>
                  </div>
                </div>

                <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                  {kitDevices.length === 0 ? (
                    <div className="col-span-1 md:col-span-2 p-6 text-center bg-white dark:bg-gray-850 rounded-2xl border border-dashed border-gray-250 text-xs text-gray-500 italic">
                      No battery devices currently assigned to this kit collection. Select an asset from the dropdown above to add it.
                    </div>
                  ) : (
                    kitDevices.map(d => (
                      <div 
                        key={d.id} 
                        onClick={() => onSelectDevice(d.id)}
                        className="p-4 bg-white dark:bg-gray-850 rounded-2xl border border-gray-100 dark:border-gray-800 hover:border-[#006e2c]/60 dark:hover:border-[#006e2c]/60 flex justify-between items-center cursor-pointer transition-all hover:shadow-sm active:scale-[0.99] group"
                        title="Click to view and edit battery asset"
                      >
                        <div className="flex items-center gap-3">
                          <img src={d.photoUrl} alt={d.name} className="w-12 h-12 rounded-xl object-cover border border-gray-100 dark:border-gray-800" />
                          <div>
                            <h4 className="font-bold text-sm text-gray-900 dark:text-white group-hover:text-[#006e2c] transition-colors">{d.name}</h4>
                            <p className="text-[10px] text-gray-500 dark:text-gray-400">{d.manufacturer} • {d.batteryType}</p>
                            <span className="text-[9px] text-[#006e2c] dark:text-[#89fa9b] font-medium block mt-0.5">Click to configure →</span>
                          </div>
                        </div>

                        <div className="text-right flex flex-col items-end justify-between min-h-[44px]">
                          <span className={`text-[10px] font-extrabold uppercase px-2 py-0.5 rounded-full ${
                            d.risk === 'Critical' 
                              ? 'bg-red-100 text-red-600 dark:bg-red-950/40 dark:text-red-400' 
                              : d.risk === 'High' 
                                ? 'bg-orange-100 text-orange-600 dark:bg-orange-950/40 dark:text-orange-400' 
                                : 'bg-green-100 text-[#006e2c] dark:bg-green-950/40 dark:text-[#89fa9b]'
                          }`}>
                            {d.risk} Risk
                          </span>
                          <button
                            type="button"
                            onClick={(e) => {
                              e.stopPropagation();
                              onUpdateDeviceKit(d.id, null);
                              addToast(`Removed "${d.name}" from "${kit.name}".`, "info");
                            }}
                            className="text-[10px] text-red-500 hover:text-red-700 font-bold hover:underline mt-1.5 focus:outline-none"
                          >
                            Remove from Kit
                          </button>
                        </div>
                      </div>
                    ))
                  )}
                </div>
              </>
            );
          })()}
        </div>
      )}

    </div>
  );
}
