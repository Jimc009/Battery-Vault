import React, { useState } from "react";
import { BatteryDevice } from "../types";
import { Play, Square, Award, AlertTriangle, ShieldCheck, Thermometer } from "lucide-react";

interface CharacterisationTestProps {
  device: BatteryDevice;
  onUpdate: (updated: BatteryDevice) => void;
  addToast: (msg: string, type: 'success' | 'warning' | 'info') => void;
}

export default function CharacterisationTest({ device, onUpdate, addToast }: CharacterisationTestProps) {
  const [simDays, setSimDays] = useState<number>(30);

  const handleStartTest = () => {
    const updated: BatteryDevice = {
      ...device,
      testStatus: 'running',
      testStartTime: new Date().toISOString(),
      chargeHistory: [
        {
          id: 'test-start-' + Date.now(),
          date: new Date().toISOString().split('T')[0],
          action: 'test_start',
          notes: 'Started Battery Characterisation Test. Device placed in long-term storage state.'
        },
        ...(device.chargeHistory || [])
      ]
    };
    onUpdate(updated);
    addToast("Battery Characterisation Test is now active! Store the device unused until charge is depleted.", "info");
  };

  const handleFinishTest = () => {
    if (!device.testStartTime) return;

    // Simulate safe storage duration based on user choice or default days
    const daysSurvived = simDays;
    const estSelfDischarge = Math.round((100 / daysSurvived) * 10) / 10; // e.g. 3.3% per day
    const recommendationInterval = Math.round(daysSurvived * 0.65); // 60-70% safety margin

    const testRecord = {
      startDate: device.testStartTime.split('T')[0],
      endDate: new Date().toISOString().split('T')[0],
      daysSurvived,
      estimatedSelfDischarge: estSelfDischarge,
      confidence: 90
    };

    const updated: BatteryDevice = {
      ...device,
      testStatus: 'completed',
      testStartTime: null,
      maxStorageInterval: recommendationInterval, // Update care plan interval based on 65% observed
      testHistory: [testRecord, ...device.testHistory],
      chargeHistory: [
        {
          id: 'test-finish-' + Date.now(),
          date: new Date().toISOString().split('T')[0],
          action: 'test_finish',
          notes: `Completed Characterisation Test. Survived ${daysSurvived} days unused. Recommended safe recharge interval adjusted to ${recommendationInterval} days.`
        },
        ...(device.chargeHistory || [])
      ]
    };

    onUpdate(updated);
    addToast(`Characterisation Test Complete! Recommended storage interval: ${recommendationInterval} days.`, "success");
  };

  return (
    <div className="bg-[#f4f3f7] dark:bg-gray-800 p-6 rounded-3xl border border-gray-200 dark:border-gray-700 space-y-4">
      
      {/* Title */}
      <div className="flex items-center gap-2 border-b border-gray-200 dark:border-gray-700 pb-3">
        <Thermometer className="h-5 w-5 text-[#006e2c] dark:text-[#89fa9b]" />
        <h3 className="font-bold text-base text-gray-900 dark:text-white">Battery Characterisation Test</h3>
      </div>

      <p className="text-xs text-gray-500 dark:text-gray-400 leading-normal">
        By storing this device unused and recording how long it survives, Battery Vault calculates precise safe storage duration care plans specific to your device's unique cell state.
      </p>

      {device.testStatus === 'running' ? (
        <div className="space-y-4">
          <div className="p-4 bg-orange-50 dark:bg-orange-950/20 border border-orange-200 dark:border-orange-900 rounded-2xl flex items-center gap-3">
            <span className="relative flex h-3 w-3">
              <span className="animate-ping absolute inline-flex h-full w-full rounded-full bg-orange-400 opacity-75"></span>
              <span className="relative inline-flex rounded-full h-3 w-3 bg-orange-500"></span>
            </span>
            <div className="flex-grow">
              <p className="text-xs font-bold text-orange-850 dark:text-orange-300">Active Test Running</p>
              <p className="text-[10px] text-gray-500 dark:text-gray-400 mt-0.5">Started on {device.testStartTime?.split('T')[0]}</p>
            </div>
          </div>

          {/* Simulated slider for days survived to make review/usage immediate & interactive */}
          <div className="space-y-1">
            <div className="flex justify-between text-xs text-gray-600 dark:text-gray-400">
              <span>Days Survived Unused (Simulation)</span>
              <span className="font-mono font-bold text-gray-950 dark:text-white">{simDays} Days</span>
            </div>
            <input 
              type="range" 
              min="10" 
              max="150" 
              value={simDays}
              onChange={(e) => setSimDays(parseInt(e.target.value))}
              className="w-full h-2 bg-gray-200 dark:bg-gray-700 rounded-lg appearance-none cursor-pointer accent-[#006e2c]"
            />
            <p className="text-[9px] text-gray-400 leading-normal">
              Slide to adjust how many days the device was left in storage before dropping to storage depletion state.
            </p>
          </div>

          <button
            type="button"
            onClick={handleFinishTest}
            className="w-full h-11 bg-red-600 hover:bg-red-700 text-white rounded-xl text-sm font-semibold flex items-center justify-center gap-2 transition-colors shadow-sm"
          >
            <Square className="h-4 w-4" /> Stop & Finish Test
          </button>
        </div>
      ) : (
        <div className="space-y-4">
          <div className="p-4 bg-gray-50 dark:bg-gray-900/30 rounded-2xl border border-gray-150 dark:border-gray-800">
            <p className="text-xs text-gray-600 dark:text-gray-400 leading-relaxed">
              **Recommended margin**: Battery Vault automatically suggests recharging at **60–70%** of observed safe duration to provide a safety margin.
            </p>
            <p className="text-[10px] text-gray-400 mt-2 font-semibold">
              ⚠️ Note: This is an estimation algorithm based on user testing, not a direct real-time measure of electrochemical resistance.
            </p>
          </div>

          <button
            type="button"
            onClick={handleStartTest}
            className="w-full h-11 bg-[#006e2c] hover:opacity-90 text-white rounded-xl text-sm font-semibold flex items-center justify-center gap-2 transition-opacity shadow-sm"
          >
            <Play className="h-4 w-4" /> Start Characterisation Test
          </button>
        </div>
      )}

      {/* Test History List */}
      {device.testHistory && device.testHistory.length > 0 && (
        <div className="space-y-2 mt-4">
          <h4 className="text-xs font-bold text-gray-800 dark:text-gray-300">Previous Test History</h4>
          <div className="space-y-2 max-h-36 overflow-y-auto">
            {device.testHistory.map((th, idx) => (
              <div key={idx} className="p-3 bg-white dark:bg-gray-850 rounded-xl border border-gray-150 dark:border-gray-700 flex justify-between items-center text-xs">
                <div>
                  <div className="font-bold text-gray-950 dark:text-white">Survived {th.daysSurvived} days</div>
                  <div className="text-[10px] text-gray-400">{th.startDate} to {th.endDate}</div>
                </div>
                <div className="text-right">
                  <span className="font-mono text-[11px] font-bold text-blue-600 dark:text-blue-400">~{th.estimatedSelfDischarge}%/day</span>
                  <div className="text-[9px] text-gray-400">Est. discharge</div>
                </div>
              </div>
            ))}
          </div>
        </div>
      )}

    </div>
  );
}
