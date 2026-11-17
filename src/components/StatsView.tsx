import React from "react";
import { BatteryDevice } from "../types";
import { TrendingUp, Award, AlertOctagon, History, Download, Calendar, ShieldAlert } from "lucide-react";

interface StatsViewProps {
  devices: BatteryDevice[];
  onSelectDevice: (deviceId: string) => void;
}

export default function StatsView({ devices, onSelectDevice }: StatsViewProps) {
  // Compute metrics based on live devices state
  const totalCount = devices.length;
  const healthyCount = devices.filter(d => d.risk === 'Low' || d.risk === 'Medium').length;
  const criticalCount = devices.filter(d => d.risk === 'Critical').length;
  const attentionCount = devices.filter(d => d.risk === 'High' || d.risk === 'Critical').length;

  const healthyPercent = totalCount > 0 ? Math.round((healthyCount / totalCount) * 100) : 100;

  // Most active devices
  const sortedByChargeCount = [...devices].sort((a, b) => ((b.chargeHistory || []).length) - ((a.chargeHistory || []).length));
  const highUtilityDevices = sortedByChargeCount.slice(0, 3);

  // Inactive risks (longest since last charged)
  const inactiveRisks = [...devices].sort((a, b) => {
    return new Date(a.lastChargedDate).getTime() - new Date(b.lastChargedDate).getTime();
  }).slice(0, 3);

  return (
    <div className="space-y-6 pb-12">
      {/* Title */}
      <div className="flex flex-col md:flex-row justify-between items-start md:items-end gap-md pt-2">
        <div>
          <h2 className="text-2xl font-bold tracking-tight text-gray-900 dark:text-white">Statistics & Trends</h2>
          <p className="text-sm text-gray-500 dark:text-gray-400">Fleet-wide health insights for the current cycle</p>
        </div>
        <div className="flex gap-2">
          <button className="flex items-center gap-1 text-xs px-3.5 py-2 bg-gray-100 dark:bg-gray-800 hover:bg-gray-200 text-gray-700 dark:text-gray-300 rounded-full font-semibold transition-all">
            <Calendar className="h-3.5 w-3.5" /> Last 30 Days
          </button>
          <button 
            type="button"
            onClick={() => window.print()}
            className="flex items-center gap-1 text-xs px-3.5 py-2 bg-[#006e2c] hover:opacity-90 text-white rounded-full font-semibold transition-all shadow-sm"
          >
            <Download className="h-3.5 w-3.5" /> Export PDF Report
          </button>
        </div>
      </div>

      {/* Bento Grid Charts */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-6">
        
        {/* Average Battery Health Trend (Line Chart SVG) */}
        <div className="lg:col-span-8 p-6 bg-white dark:bg-gray-850 rounded-3xl border border-gray-100 dark:border-gray-800 shadow-sm flex flex-col gap-4">
          <div className="flex justify-between items-center">
            <h3 className="text-base font-bold text-gray-900 dark:text-white">Average Battery Health Trend</h3>
            <div className="flex items-center gap-1 text-[#006e2c] dark:text-[#89fa9b] font-semibold text-xs">
              <TrendingUp className="h-4 w-4" /> +2.4% vs last period
            </div>
          </div>

          <div className="h-64 w-full relative pt-6 flex items-end">
            {/* SVG Line path for visual premium feel */}
            <svg className="absolute inset-0 h-full w-full opacity-10 dark:opacity-20 pointer-events-none" viewBox="0 0 600 200" preserveAspectRatio="none">
              <defs>
                <linearGradient id="chartGrad" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="0%" stopColor="#006e2c" />
                  <stop offset="100%" stopColor="#006e2c" stopOpacity="0" />
                </linearGradient>
              </defs>
              <path d="M0,160 Q100,150 200,170 T400,110 T600,60 L600,200 L0,200 Z" fill="url(#chartGrad)" />
              <path d="M0,160 Q100,150 200,170 T400,110 T600,60" fill="none" stroke="#006e2c" strokeWidth="3" strokeLinecap="round" />
            </svg>

            {/* Simulated interactive points */}
            <div className="w-full flex justify-between px-4 z-10">
              {['APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP'].map((mon, idx) => {
                const heights = ['h-24', 'h-20', 'h-28', 'h-24', 'h-32', 'h-40'];
                const isActive = mon === 'SEP';
                return (
                  <div key={mon} className="flex-1 flex flex-col items-center gap-2 group cursor-pointer">
                    <div className="w-full relative flex justify-center items-end h-32 bg-gray-100/10 dark:bg-gray-800/10 rounded-t-xl">
                      <div className={`w-1 rounded-full bg-[#006e2c]/30 group-hover:bg-[#006e2c]/80 transition-all ${heights[idx]} ${isActive ? 'bg-[#006e2c]' : ''}`} />
                      <div className={`absolute bottom-0 w-2 h-2 rounded-full bg-[#006e2c] border-2 border-white dark:border-gray-900 group-hover:scale-125 transition-transform ${isActive ? 'scale-125 ring-4 ring-[#006e2c]/20' : 'opacity-70'}`} style={{ bottom: idx === 5 ? '80px' : idx === 4 ? '60px' : '40px' }} />
                    </div>
                    <span className={`text-[10px] tracking-wider font-mono ${isActive ? 'text-[#006e2c] font-bold' : 'text-gray-400'}`}>
                      {mon}
                    </span>
                  </div>
                );
              })}
            </div>
          </div>
        </div>

        {/* Fleet Health Donut Chart */}
        <div className="lg:col-span-4 p-6 bg-white dark:bg-gray-850 rounded-3xl border border-gray-100 dark:border-gray-800 shadow-sm flex flex-col justify-between">
          <h3 className="text-base font-bold text-gray-900 dark:text-white mb-4">Fleet Health Status</h3>
          
          <div className="flex justify-center items-center py-4 relative">
            <svg className="w-36 h-36 transform -rotate-90">
              <circle className="text-gray-100 dark:text-gray-800" cx="72" cy="72" fill="transparent" r="58" stroke="currentColor" strokeWidth="12" />
              <circle 
                className="text-[#006e2c]" 
                cx="72" 
                cy="72" 
                fill="transparent" 
                r="58" 
                stroke="currentColor" 
                strokeDasharray="364.4" 
                strokeDashoffset={totalCount > 0 ? 364.4 - (364.4 * healthyPercent) / 100 : 0} 
                strokeLinecap="round"
                strokeWidth="12" 
              />
            </svg>
            <div className="absolute flex flex-col items-center">
              <span className="text-3xl font-extrabold text-gray-900 dark:text-white">{healthyPercent}%</span>
              <span className="text-[10px] text-gray-500 uppercase tracking-wider font-bold">Stable</span>
            </div>
          </div>

          <div className="space-y-2 mt-4">
            <div className="flex items-center justify-between text-xs font-semibold text-gray-600 dark:text-gray-400">
              <div className="flex items-center gap-1.5">
                <span className="w-2.5 h-2.5 rounded-full bg-[#006e2c]" />
                <span>Healthy / Stable</span>
              </div>
              <span className="text-gray-950 dark:text-white font-bold">{healthyCount} units</span>
            </div>
            <div className="flex items-center justify-between text-xs font-semibold text-gray-600 dark:text-gray-400">
              <div className="flex items-center gap-1.5">
                <span className="w-2.5 h-2.5 rounded-full bg-red-500" />
                <span>Critical / Attention</span>
              </div>
              <span className="text-gray-950 dark:text-white font-bold">{attentionCount} units</span>
            </div>
          </div>
        </div>

      </div>

      {/* Multi-List Metrics Section */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
        
        {/* High Utility Equipment */}
        <div className="flex flex-col gap-3">
          <div className="flex items-center gap-2 px-1">
            <Award className="h-5 w-5 text-[#006e2c]" />
            <h3 className="text-base font-bold text-gray-900 dark:text-white">High Utility</h3>
          </div>
          <div className="bg-[#f4f3f7]/50 dark:bg-gray-800/40 rounded-2xl overflow-hidden border border-gray-150 dark:border-gray-800 divide-y divide-gray-150 dark:divide-gray-800">
            {highUtilityDevices.map(d => (
              <div 
                key={d.id} 
                onClick={() => onSelectDevice(d.id)}
                className="flex items-center gap-3 p-4 hover:bg-[#efedf1]/80 dark:hover:bg-gray-850/80 transition-colors cursor-pointer group"
                title="Click to view and edit battery asset"
              >
                <div className="w-9 h-9 rounded-lg bg-[#006e2c]/10 text-[#006e2c] group-hover:bg-[#006e2c] group-hover:text-white transition-colors flex items-center justify-center font-bold text-xs">
                  {(d.chargeHistory || []).filter(h => h.action === 'charge').length}
                </div>
                <div className="flex-1">
                  <div className="text-xs font-bold text-gray-950 dark:text-white group-hover:text-[#006e2c] transition-colors">{d.name}</div>
                  <div className="text-[10px] text-gray-500 dark:text-gray-400">{d.manufacturer} {d.model}</div>
                </div>
                <div className="text-right">
                  <span className="text-xs font-bold text-[#006e2c] dark:text-[#89fa9b]">{d.capacity} mAh</span>
                  <div className="text-[9px] text-gray-500 uppercase tracking-wider font-bold">Capacity</div>
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Inactive Risk List */}
        <div className="flex flex-col gap-3">
          <div className="flex items-center gap-2 px-1">
            <AlertOctagon className="h-5 w-5 text-red-500" />
            <h3 className="text-base font-bold text-gray-900 dark:text-white">Inactive Risk</h3>
          </div>
          <div className="bg-[#f4f3f7]/50 dark:bg-gray-800/40 rounded-2xl overflow-hidden border border-gray-150 dark:border-gray-800 divide-y divide-gray-150 dark:divide-gray-800 border-l-4 border-l-red-500">
            {inactiveRisks.map(d => {
              const daysSinceCharge = Math.floor((Date.now() - new Date(d.lastChargedDate).getTime()) / (1000 * 60 * 60 * 24));
              return (
                <div 
                  key={d.id} 
                  onClick={() => onSelectDevice(d.id)}
                  className="flex items-center gap-3 p-4 hover:bg-[#efedf1]/80 dark:hover:bg-gray-850/80 transition-colors cursor-pointer group"
                  title="Click to view and edit battery asset"
                >
                  <div className="w-9 h-9 rounded-lg bg-red-100 dark:bg-red-950/20 text-red-600 flex items-center justify-center">
                    <History className="h-4 w-4" />
                  </div>
                  <div className="flex-grow">
                    <div className="text-xs font-bold text-gray-950 dark:text-white group-hover:text-[#006e2c] transition-colors">{d.name}</div>
                    <div className="text-[10px] text-red-600 dark:text-red-400 font-medium">Idle for {daysSinceCharge} days</div>
                  </div>
                </div>
              );
            })}
          </div>
        </div>

        {/* upcoming warranties / tests completed */}
        <div className="flex flex-col gap-3">
          <div className="flex items-center gap-2 px-1">
            <ShieldAlert className="h-5 w-5 text-blue-600" />
            <h3 className="text-base font-bold text-gray-900 dark:text-white">Warranty Events</h3>
          </div>
          <div className="bg-[#f4f3f7]/50 dark:bg-gray-800/40 rounded-2xl overflow-hidden border border-gray-150 dark:border-gray-800 divide-y divide-gray-150 dark:divide-gray-800">
            {devices.filter(d => d.warrantyExpiry).slice(0, 3).map(d => {
              const expiryDate = new Date(d.warrantyExpiry!);
              const daysLeft = Math.ceil((expiryDate.getTime() - Date.now()) / (1000 * 60 * 60 * 24));
              const isExpired = daysLeft < 0;
              return (
                <div 
                  key={d.id} 
                  onClick={() => onSelectDevice(d.id)}
                  className="flex items-center gap-3 p-4 hover:bg-[#efedf1]/80 dark:hover:bg-gray-850/80 transition-colors cursor-pointer group"
                  title="Click to view and edit battery asset"
                >
                  <div className="w-9 h-9 rounded-lg bg-blue-100 dark:bg-blue-900/10 text-blue-600 flex items-center justify-center">
                    <Calendar className="h-4 w-4" />
                  </div>
                  <div className="flex-1">
                    <div className="text-xs font-bold text-gray-950 dark:text-white group-hover:text-[#006e2c] transition-colors">{d.name}</div>
                    <div className="text-[10px] text-gray-500 dark:text-gray-400 font-medium">Exp: {d.warrantyExpiry}</div>
                  </div>
                  <span className={`text-[10px] font-bold px-2 py-0.5 rounded-full ${isExpired ? 'bg-red-100 text-red-600' : 'bg-blue-50 text-blue-600 dark:bg-blue-950/20'}`}>
                    {isExpired ? 'Expired' : `${daysLeft}d left`}
                  </span>
                </div>
              );
            })}
          </div>
        </div>

      </div>
    </div>
  );
}
