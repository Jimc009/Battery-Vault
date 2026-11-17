import React from "react";
import { BatteryDevice } from "../types";
import { 
  Search, ShieldAlert, Heart, Calendar, Zap, AlertTriangle, 
  HelpCircle, MoreHorizontal, QrCode, Clipboard, Trash2, Edit 
} from "lucide-react";

interface DashboardProps {
  devices: BatteryDevice[];
  searchQuery: string;
  setSearchQuery: (query: string) => void;
  filterStatus: 'all' | 'healthy' | 'attention' | 'overdue';
  setFilterStatus: (filter: 'all' | 'healthy' | 'attention' | 'overdue') => void;
  onSelectDevice: (deviceId: string) => void;
  onQuickCharge: (deviceId: string) => void;
  onLaunchAddDevice: () => void;
  onLaunchAssessment: (deviceId: string) => void;
  username: string;
  welcomeMessage: string;
}

export default function Dashboard({
  devices,
  searchQuery,
  setSearchQuery,
  filterStatus,
  setFilterStatus,
  onSelectDevice,
  onQuickCharge,
  onLaunchAddDevice,
  onLaunchAssessment,
  username,
  welcomeMessage
}: DashboardProps) {

  // Dynamic risk calculation helper so metrics and filtering are 100% synchronized
  const getEffectiveRisk = (d: BatteryDevice): 'Low' | 'Medium' | 'High' | 'Critical' => {
    const daysSinceCharge = Math.floor((Date.now() - new Date(d.lastChargedDate).getTime()) / (1000 * 60 * 60 * 24));
    const daysUntilRecharge = d.maxStorageInterval - daysSinceCharge;

    if (daysUntilRecharge <= 0) return 'Critical';
    if (daysUntilRecharge <= 5) return 'High';
    if (d.risk === 'Critical') return 'Critical';
    if (d.risk === 'High') return 'High';
    if (d.risk === 'Medium') return 'Medium';
    return 'Low';
  };

  // Filter logic
  const filteredDevices = devices.filter(d => {
    const query = searchQuery.trim().toLowerCase();
    const matchesSearch = !query || 
                         d.name.toLowerCase().includes(query) ||
                         d.manufacturer.toLowerCase().includes(query) ||
                         d.model.toLowerCase().includes(query) ||
                         d.category.toLowerCase().includes(query);
    
    const effRisk = getEffectiveRisk(d);

    if (filterStatus === 'all') return matchesSearch;
    if (filterStatus === 'healthy') return matchesSearch && (effRisk === 'Low' || effRisk === 'Medium');
    if (filterStatus === 'attention') return matchesSearch && effRisk === 'High';
    if (filterStatus === 'overdue') return matchesSearch && effRisk === 'Critical';
    return matchesSearch;
  });

  // Calculate count metrics
  const totalCount = devices.length;
  const healthyCount = devices.filter(d => {
    const r = getEffectiveRisk(d);
    return r === 'Low' || r === 'Medium';
  }).length;
  const attentionCount = devices.filter(d => getEffectiveRisk(d) === 'High').length;
  const overdueCount = devices.filter(d => getEffectiveRisk(d) === 'Critical').length;

  const getRiskColor = (risk: 'Low' | 'Medium' | 'High' | 'Critical') => {
    switch (risk) {
      case 'Critical': return 'bg-red-500 text-white';
      case 'High': return 'bg-orange-500 text-white';
      case 'Medium': return 'bg-yellow-500 text-gray-900';
      default: return 'bg-[#006e2c] text-white';
    }
  };

  const getRiskBorder = (risk: 'Low' | 'Medium' | 'High' | 'Critical') => {
    switch (risk) {
      case 'Critical': return 'border-red-200 dark:border-red-900/30';
      case 'High': return 'border-orange-200 dark:border-orange-900/30';
      case 'Medium': return 'border-yellow-200 dark:border-yellow-900/30';
      default: return 'border-green-200 dark:border-green-900/30';
    }
  };

  return (
    <div className="space-y-6">
      
      {/* Top Welcome Title */}
      <div className="space-y-1">
        <h2 className="text-2xl font-extrabold tracking-tight text-gray-900 dark:text-white">{welcomeMessage}, {username}</h2>
        <p className="text-xs font-semibold text-[#006e2c] dark:text-[#89fa9b] tracking-wider uppercase font-mono">
          {new Date().toLocaleDateString(undefined, { weekday: 'long', month: 'short', day: 'numeric', year: 'numeric' })}
        </p>
      </div>

      {/* Modern Search */}
      <div className="relative max-w-lg">
        <Search className="absolute left-4 top-1/2 -translate-y-1/2 text-gray-400 dark:text-gray-500 h-5 w-5" />
        <input 
          type="text" 
          value={searchQuery}
          onChange={(e) => setSearchQuery(e.target.value)}
          placeholder="Search battery vault assets..."
          className="w-full bg-[#efedf1] dark:bg-gray-800 rounded-full py-4 pl-12 pr-6 text-sm dark:text-white focus:outline-none focus:ring-2 focus:ring-[#006e2c] transition-all"
        />
      </div>

      {/* Summary Metrics (Bento Style) */}
      <section className="grid grid-cols-2 lg:grid-cols-4 gap-4">
        <button 
          onClick={() => setFilterStatus('all')}
          className={`p-5 rounded-[24px] border text-left flex flex-col justify-between transition-all ${
            filterStatus === 'all' 
              ? 'bg-[#efedf1] dark:bg-gray-800 border-[#006e2c] ring-2 ring-[#006e2c]/10' 
              : 'bg-white dark:bg-gray-850 border-gray-100 dark:border-gray-800 hover:shadow-sm'
          }`}
        >
          <span className="text-xs font-bold text-gray-400 dark:text-gray-500 uppercase tracking-wider">Total</span>
          <span className="text-3xl font-extrabold text-[#006e2c] dark:text-[#89fa9b] mt-3">{totalCount}</span>
        </button>

        <button 
          onClick={() => setFilterStatus(filterStatus === 'healthy' ? 'all' : 'healthy')}
          className={`p-5 rounded-[24px] border text-left flex flex-col justify-between transition-all ${
            filterStatus === 'healthy' 
              ? 'bg-[#efedf1] dark:bg-gray-800 border-[#006e2c] ring-2 ring-[#006e2c]/10' 
              : 'bg-white dark:bg-gray-850 border-gray-100 dark:border-gray-800 hover:shadow-sm'
          }`}
        >
          <span className="text-xs font-bold text-gray-400 dark:text-gray-500 uppercase tracking-wider">Healthy</span>
          <span className="text-3xl font-extrabold text-green-600 dark:text-green-400 mt-3">{healthyCount}</span>
        </button>

        <button 
          onClick={() => setFilterStatus(filterStatus === 'attention' ? 'all' : 'attention')}
          className={`p-5 rounded-[24px] border text-left flex flex-col justify-between transition-all ${
            filterStatus === 'attention' 
              ? 'bg-[#efedf1] dark:bg-gray-800 border-[#006e2c] ring-2 ring-[#006e2c]/10' 
              : 'bg-white dark:bg-gray-850 border-gray-100 dark:border-gray-800 hover:shadow-sm'
          }`}
        >
          <span className="text-xs font-bold text-gray-400 dark:text-gray-500 uppercase tracking-wider">Attention</span>
          <span className="text-3xl font-extrabold text-orange-500 mt-3">{attentionCount}</span>
        </button>

        <button 
          onClick={() => setFilterStatus(filterStatus === 'overdue' ? 'all' : 'overdue')}
          className={`p-5 rounded-[24px] border text-left flex flex-col justify-between transition-all ${
            filterStatus === 'overdue' 
              ? 'bg-[#efedf1] dark:bg-gray-800 border-[#006e2c] ring-2 ring-[#006e2c]/10' 
              : 'bg-white dark:bg-gray-850 border-gray-100 dark:border-gray-800 hover:shadow-sm'
          }`}
        >
          <span className="text-xs font-bold text-gray-400 dark:text-gray-500 uppercase tracking-wider">Overdue</span>
          <span className="text-3xl font-extrabold text-red-500 mt-3">{overdueCount}</span>
        </button>
      </section>

      {/* Dynamic List Section */}
      <div className="space-y-4">
        <div className="flex justify-between items-center px-1">
          <h3 className="font-extrabold text-lg text-gray-900 dark:text-white flex items-center gap-2">
            <Zap className="h-5 w-5 text-[#006e2c]" /> Maintenance Fleet
          </h3>
          <div className="flex items-center gap-3">
            {filterStatus !== 'all' && (
              <button 
                onClick={() => setFilterStatus('all')} 
                className="text-xs text-[#006e2c] dark:text-[#89fa9b] font-bold hover:underline"
              >
                Clear Filter ({filterStatus})
              </button>
            )}
            <span className="text-xs text-gray-400 font-bold">{filteredDevices.length} assets displayed</span>
          </div>
        </div>

        {filteredDevices.length === 0 ? (
          <div className="p-12 text-center bg-white dark:bg-gray-850 rounded-[28px] border border-dashed border-gray-200 dark:border-gray-800">
            <HelpCircle className="h-10 w-10 text-gray-300 dark:text-gray-600 mx-auto mb-3" />
            <h4 className="text-sm font-bold text-gray-800 dark:text-gray-200">No matching battery vault assets</h4>
            <p className="text-xs text-gray-500 dark:text-gray-400 mt-1">Try refining your filters or add a new rechargeable device.</p>
            <div className="flex justify-center gap-3 mt-4">
              {filterStatus !== 'all' && (
                <button 
                  onClick={() => setFilterStatus('all')}
                  className="px-4 py-2 bg-gray-200 dark:bg-gray-800 text-gray-800 dark:text-white rounded-full text-xs font-semibold hover:opacity-90"
                >
                  Show All Devices
                </button>
              )}
              <button 
                onClick={onLaunchAddDevice}
                className="px-4 py-2 bg-[#006e2c] text-white rounded-full text-xs font-semibold hover:opacity-90"
              >
                Add Device
              </button>
            </div>
          </div>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
            {filteredDevices.map(d => {
              const daysSinceCharge = Math.floor((Date.now() - new Date(d.lastChargedDate).getTime()) / (1000 * 60 * 60 * 24));
              const daysUntilRecharge = d.maxStorageInterval - daysSinceCharge;
              const isOverdue = daysUntilRecharge <= 0;
              const effRisk = getEffectiveRisk(d);

              return (
                <div 
                  key={d.id}
                  onClick={() => onSelectDevice(d.id)}
                  className={`bg-white dark:bg-gray-850 p-5 rounded-[28px] border hover:shadow-md transition-all flex flex-col sm:flex-row gap-4 group cursor-pointer ${getRiskBorder(effRisk)}`}
                  title="Click to open device parameters and history"
                >
                  {/* Photo Wrapper */}
                  <div className="w-full sm:w-28 h-28 rounded-2xl overflow-hidden bg-gray-50 dark:bg-gray-800 border border-gray-100 dark:border-gray-700 flex-shrink-0 relative">
                    <img src={d.photoUrl} alt={d.name} className="w-full h-full object-cover transition-transform group-hover:scale-105" />
                    
                    {/* Floating chemistry badge */}
                    <span className="absolute bottom-2 left-2 text-[9px] bg-black/60 backdrop-blur-md text-white px-2 py-0.5 rounded-md font-mono tracking-wider">
                      {d.batteryType}
                    </span>
                  </div>

                  {/* Info Column */}
                  <div className="flex-1 flex flex-col justify-between">
                    <div>
                      <div className="flex justify-between items-start gap-2">
                        <h4 
                          className="font-extrabold text-sm text-gray-900 dark:text-white group-hover:text-[#006e2c] transition-colors leading-tight"
                        >
                          {d.name}
                        </h4>
                        <span className={`text-[9px] font-extrabold uppercase px-2 py-0.5 rounded-full ${getRiskColor(effRisk)}`}>
                          {effRisk}
                        </span>
                      </div>
                      <p className="text-[11px] text-gray-500 dark:text-gray-400 mt-1">{d.manufacturer} • {d.model}</p>
                    </div>

                    <div className="space-y-1.5 mt-3 sm:mt-0">
                      {/* Risk & Maintenance timeline */}
                      <div className="flex justify-between items-center text-[10px] font-bold text-gray-500 dark:text-gray-400 uppercase tracking-wide">
                        <span>Recharge Reminders</span>
                        {isOverdue ? (
                          <span className="text-red-500 animate-pulse flex items-center gap-0.5">
                            <AlertTriangle className="h-3 w-3" /> Overdue {Math.abs(daysUntilRecharge)}d
                          </span>
                        ) : (
                          <span className="text-gray-900 dark:text-white">Due in {daysUntilRecharge}d</span>
                        )}
                      </div>

                      {/* Spark line bar indicating progress */}
                      <div className="h-2 w-full bg-gray-100 dark:bg-gray-800 rounded-full overflow-hidden">
                        <div 
                          className="h-full rounded-full bg-[#006e2c]"
                          style={{ width: `${Math.max(Math.min((daysSinceCharge / d.maxStorageInterval) * 100, 100), 5)}%` }}
                        />
                      </div>
                    </div>

                    {/* Quick charge & action buttons */}
                    <div className="flex justify-between items-center mt-3 pt-3 border-t border-gray-100 dark:border-gray-850">
                      <div className="flex gap-2">
                        <button
                          type="button"
                          onClick={(e) => {
                            e.stopPropagation();
                            onSelectDevice(d.id);
                          }}
                          className="text-[11px] font-extrabold text-gray-600 dark:text-gray-400 hover:text-[#006e2c] transition-colors"
                        >
                          Open Details
                        </button>
                        {!d.assessment && (
                          <button
                            type="button"
                            onClick={(e) => {
                              e.stopPropagation();
                              onLaunchAssessment(d.id);
                            }}
                            className="text-[11px] text-[#006e2c] font-bold flex items-center gap-0.5 hover:underline"
                          >
                            <HelpCircle className="h-3 w-3" /> Calibrate
                          </button>
                        )}
                      </div>

                      <button
                        type="button"
                        onClick={(e) => {
                          e.stopPropagation();
                          onQuickCharge(d.id);
                        }}
                        className="bg-[#006e2c]/10 text-[#006e2c] hover:bg-[#006e2c] hover:text-white transition-all text-xs font-bold px-4 py-1.5 rounded-full"
                      >
                        Quick Charge
                      </button>
                    </div>
                  </div>

                </div>
              );
            })}
          </div>
        )}
      </div>

    </div>
  );
}
