import React, { useState } from "react";
import { BatteryDevice } from "../types";
import { HelpCircle, ChevronRight, Check, AlertTriangle, ShieldCheck, RefreshCw } from "lucide-react";

interface AssessmentWizardProps {
  device: BatteryDevice;
  onComplete: (updatedDevice: BatteryDevice) => void;
  onClose: () => void;
}

export default function AssessmentWizard({ device, onComplete, onClose }: AssessmentWizardProps) {
  const [step, setStep] = useState<number>(1);
  const [approximateAge, setApproximateAge] = useState<string>("6-12 months");
  const [previousHabits, setPreviousHabits] = useState<string>("Occasional");
  const [currentCondition, setCurrentCondition] = useState<string>("Good");
  const [storageLocation, setStorageLocation] = useState<string>("Indoors");
  const [batteryReplaced, setBatteryReplaced] = useState<string>("No");

  const stepsCount = 5;

  const handleNext = () => {
    if (step < stepsCount) {
      setStep(step + 1);
    } else {
      // Calculate Confidence Score and Risk Score based on inputs
      let confidenceScore = 80;
      let riskScore = 20;
      let suggestedInterval = 45; // Default in days

      // Age factors
      if (approximateAge === "5+ years") {
        confidenceScore -= 30;
        riskScore += 40;
        suggestedInterval = 21;
      } else if (approximateAge === "2-5 years") {
        confidenceScore -= 15;
        riskScore += 25;
        suggestedInterval = 30;
      } else if (approximateAge === "Less than 3 months") {
        confidenceScore += 15;
        suggestedInterval = 60;
      }

      // Habits
      if (previousHabits === "Stored for long periods" || previousHabits === "Rare") {
        confidenceScore -= 20;
        riskScore += 30;
        suggestedInterval -= 14;
      } else if (previousHabits === "Regular") {
        confidenceScore += 10;
      }

      // Condition
      if (currentCondition === "Poor") {
        confidenceScore -= 30;
        riskScore += 50;
        suggestedInterval = 14;
      } else if (currentCondition === "Excellent") {
        confidenceScore += 10;
        suggestedInterval += 15;
      }

      // Storage location
      if (["Garage", "Vehicle", "Shed", "Loft"].includes(storageLocation)) {
        riskScore += 15; // Unstable temperatures accelerate self-discharge
        suggestedInterval -= 10;
      }

      // Replaced
      if (batteryReplaced === "Yes") {
        confidenceScore = Math.min(confidenceScore + 20, 100);
        riskScore = Math.max(riskScore - 15, 10);
      }

      // Clamp results
      confidenceScore = Math.max(Math.min(confidenceScore, 100), 10);
      riskScore = Math.max(Math.min(riskScore, 100), 5);
      suggestedInterval = Math.max(suggestedInterval, 7);

      const riskLevel: 'Low' | 'Medium' | 'High' | 'Critical' = 
        riskScore > 60 ? 'Critical' : riskScore > 40 ? 'High' : riskScore > 20 ? 'Medium' : 'Low';

      const updatedDevice: BatteryDevice = {
        ...device,
        confidence: confidenceScore,
        risk: riskLevel,
        maxStorageInterval: suggestedInterval,
        assessment: {
          approximateAge,
          previousHabits,
          currentCondition,
          storageLocation,
          batteryReplaced,
          confidenceScore,
          riskScore,
          suggestedInterval
        },
        chargeHistory: [
          {
            id: 'assess-evt-' + Date.now(),
            date: new Date().toISOString().split('T')[0],
            action: 'maintenance_check',
            notes: `Calculated health indices via Assessment Wizard: Suggested recharge interval ${suggestedInterval} days.`
          },
          ...(device.chargeHistory || [])
        ]
      };

      onComplete(updatedDevice);
    }
  };

  return (
    <div className="bg-[#f4f3f7] dark:bg-gray-800 p-6 rounded-3xl border border-gray-200 dark:border-gray-700">
      
      {/* Title */}
      <div className="flex justify-between items-center mb-4 border-b border-gray-200 dark:border-gray-700 pb-3">
        <div className="flex items-center gap-2">
          <HelpCircle className="h-5 w-5 text-[#006e2c] dark:text-[#89fa9b]" />
          <h3 className="font-bold text-base text-gray-900 dark:text-white">Battery Assessment Wizard</h3>
        </div>
        <button type="button" onClick={onClose} className="text-gray-400 hover:text-gray-600 text-xs font-bold">
          Cancel
        </button>
      </div>

      {/* Progress Bar */}
      <div className="h-1 w-full bg-gray-200 dark:bg-gray-700 rounded-full overflow-hidden mb-6">
        <div 
          className="h-full bg-[#006e2c] transition-all duration-300"
          style={{ width: `${(step / stepsCount) * 100}%` }}
        />
      </div>

      {/* Slide Questions */}
      <div className="min-h-56">
        {step === 1 && (
          <div className="space-y-4">
            <h4 className="text-sm font-semibold text-gray-800 dark:text-gray-300">1. Approximate purchase/operational age:</h4>
            <div className="grid grid-cols-2 gap-2">
              {["Less than 3 months", "3-6 months", "6-12 months", "1-2 years", "2-5 years", "5+ years", "Unknown"].map(opt => (
                <button
                  key={opt}
                  type="button"
                  onClick={() => setApproximateAge(opt)}
                  className={`p-3 text-xs font-medium rounded-xl border text-left transition-all ${
                    approximateAge === opt
                      ? 'border-[#006e2c] bg-[#006e2c]/5 text-[#006e2c] font-bold'
                      : 'border-gray-200 dark:border-gray-700 text-gray-700 dark:text-gray-350 hover:bg-white dark:hover:bg-gray-900'
                  }`}
                >
                  {opt}
                </button>
              ))}
            </div>
          </div>
        )}

        {step === 2 && (
          <div className="space-y-4">
            <h4 className="text-sm font-semibold text-gray-800 dark:text-gray-300">2. Previous battery charging & usage habits:</h4>
            <div className="grid grid-cols-1 gap-2">
              {["Regular (fully cycled, kept active)", "Occasional (used/charged every couple months)", "Rare (stored depleted or left fully charged)", "Stored for long periods (unused for over 6 months)", "Unknown"].map(opt => (
                <button
                  key={opt}
                  type="button"
                  onClick={() => setPreviousHabits(opt)}
                  className={`p-3 text-xs font-medium rounded-xl border text-left transition-all ${
                    previousHabits === opt
                      ? 'border-[#006e2c] bg-[#006e2c]/5 text-[#006e2c] font-bold'
                      : 'border-gray-200 dark:border-gray-700 text-gray-700 dark:text-gray-350 hover:bg-white dark:hover:bg-gray-900'
                  }`}
                >
                  {opt}
                </button>
              ))}
            </div>
          </div>
        )}

        {step === 3 && (
          <div className="space-y-4">
            <h4 className="text-sm font-semibold text-gray-800 dark:text-gray-300">3. Current physical/operational condition:</h4>
            <div className="grid grid-cols-2 gap-2">
              {["Excellent (looks and behaves like new)", "Good (minor cosmetic wear, reliable)", "Poor (shorter service life, slow charging)", "Unknown"].map(opt => (
                <button
                  key={opt}
                  type="button"
                  onClick={() => setCurrentCondition(opt)}
                  className={`p-3 text-xs font-medium rounded-xl border text-left transition-all ${
                    currentCondition === opt
                      ? 'border-[#006e2c] bg-[#006e2c]/5 text-[#006e2c] font-bold'
                      : 'border-gray-200 dark:border-gray-700 text-gray-700 dark:text-gray-350 hover:bg-white dark:hover:bg-gray-900'
                  }`}
                >
                  {opt}
                </button>
              ))}
            </div>
          </div>
        )}

        {step === 4 && (
          <div className="space-y-4">
            <h4 className="text-sm font-semibold text-gray-800 dark:text-gray-300">4. Primary equipment storage location:</h4>
            <div className="grid grid-cols-2 gap-2">
              {["Indoors (climate-controlled)", "Garage (uninsulated)", "Vehicle (uncontrolled heat/cold)", "Workshop", "Loft", "Shed", "Unknown"].map(opt => (
                <button
                  key={opt}
                  type="button"
                  onClick={() => setStorageLocation(opt)}
                  className={`p-3 text-xs font-medium rounded-xl border text-left transition-all ${
                    storageLocation === opt
                      ? 'border-[#006e2c] bg-[#006e2c]/5 text-[#006e2c] font-bold'
                      : 'border-gray-200 dark:border-gray-700 text-gray-700 dark:text-gray-350 hover:bg-white dark:hover:bg-gray-900'
                  }`}
                >
                  {opt}
                </button>
              ))}
            </div>
          </div>
        )}

        {step === 5 && (
          <div className="space-y-4">
            <h4 className="text-sm font-semibold text-gray-800 dark:text-gray-300">5. Has the internal rechargeable cell ever been replaced?</h4>
            <div className="grid grid-cols-2 gap-2">
              {["Yes", "No", "Unknown"].map(opt => (
                <button
                  key={opt}
                  type="button"
                  onClick={() => setBatteryReplaced(opt)}
                  className={`p-3 text-xs font-medium rounded-xl border text-left transition-all ${
                    batteryReplaced === opt
                      ? 'border-[#006e2c] bg-[#006e2c]/5 text-[#006e2c] font-bold'
                      : 'border-gray-200 dark:border-gray-700 text-gray-700 dark:text-gray-350 hover:bg-white dark:hover:bg-gray-900'
                  }`}
                >
                  {opt}
                </button>
              ))}
            </div>
          </div>
        )}
      </div>

      {/* Action Footer */}
      <div className="flex justify-between items-center mt-6 border-t border-gray-200 dark:border-gray-700 pt-3">
        <span className="text-[10px] text-gray-400 font-bold uppercase font-mono">
          Step {step} of {stepsCount}
        </span>
        <button
          type="button"
          onClick={handleNext}
          className="h-10 px-6 bg-[#006e2c] hover:opacity-90 transition-opacity text-white rounded-full text-xs font-semibold flex items-center gap-1 shadow-sm"
        >
          {step === stepsCount ? "Calculate Care Plan" : "Next Question"} <ChevronRight className="h-3.5 w-3.5" />
        </button>
      </div>

    </div>
  );
}
