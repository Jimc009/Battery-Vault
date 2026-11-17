import React, { useState } from "react";
import { BatteryDevice, CalendarEvent } from "../types";
import { ChevronLeft, ChevronRight, CheckCircle, Clock, AlertCircle, Plus, Calendar } from "lucide-react";

interface CalendarViewProps {
  devices: BatteryDevice[];
  onSelectDevice: (deviceId: string) => void;
  addToast: (msg: string, type: 'success' | 'warning' | 'info') => void;
}

export default function CalendarView({ devices, onSelectDevice, addToast }: CalendarViewProps) {
  const [currentDate, setCurrentDate] = useState<Date>(new Date(2026, 6, 21)); // Tuesday, July 21, 2026
  const [selectedDay, setSelectedDay] = useState<number>(21);

  // Generate some simulated scheduled items based on devices
  const getTasksForDay = (day: number): CalendarEvent[] => {
    // Let's create some repeatable scheduled tasks for visualization
    const tasks: CalendarEvent[] = [];
    
    devices.forEach((d, idx) => {
      // Create a deterministic day of month for reminder based on d.id
      const hash = d.name.charCodeAt(0) + d.name.charCodeAt(d.name.length - 1);
      const reminderDay = (hash % 28) + 1;
      
      if (reminderDay === day) {
        tasks.push({
          id: `task-${d.id}-${day}`,
          title: `Recharge Maintenance: ${d.name}`,
          date: `2026-07-${day < 10 ? '0' + day : day}`,
          type: 'charge',
          deviceId: d.id,
          deviceName: d.name,
          completed: day < 21 // Past is completed, current and future are pending
        });
      }

      // warranty alert
      if (d.warrantyExpiry) {
        const warrantyDay = parseInt(d.warrantyExpiry.split('-')[2]) || 15;
        if (warrantyDay === day && (idx % 3 === 0)) {
          tasks.push({
            id: `warranty-${d.id}-${day}`,
            title: `Warranty Expiration Check: ${d.name}`,
            date: `2026-07-${day < 10 ? '0' + day : day}`,
            type: 'warranty',
            deviceId: d.id,
            deviceName: d.name,
            completed: false
          });
        }
      }
    });

    return tasks;
  };

  const handleToggleTask = (taskId: string) => {
    addToast("Maintenance schedule task status toggled!", "success");
  };

  const daysInMonth = 31; // July has 31 days
  const startDayOfWeek = 3; // July 1, 2026 is Wednesday (0: Sun, 1: Mon, 2: Tue, 3: Wed...)

  const calendarCells = [];
  // Empty slots for previous month transition
  for (let i = 0; i < startDayOfWeek; i++) {
    calendarCells.push(<div key={`empty-${i}`} className="aspect-square opacity-30 text-gray-400 dark:text-gray-600 flex items-center justify-center text-sm font-medium">28</div>);
  }

  // Active days
  for (let day = 1; day <= daysInMonth; day++) {
    const isSelected = selectedDay === day;
    const isToday = day === 21;
    const dayTasks = getTasksForDay(day);
    const hasCriticalTask = dayTasks.some(t => !t.completed);

    calendarCells.push(
      <button
        key={`day-${day}`}
        type="button"
        onClick={() => setSelectedDay(day)}
        className={`aspect-square relative flex flex-col items-center justify-center rounded-2xl hover:bg-gray-100 dark:hover:bg-gray-800 transition-all text-sm font-medium ${
          isSelected 
            ? 'bg-[#006e2c] text-white ring-4 ring-[#006e2c]/20 hover:bg-[#006e2c]' 
            : isToday 
              ? 'border-2 border-[#006e2c] text-[#006e2c]' 
              : 'text-gray-800 dark:text-gray-200'
        }`}
      >
        <span>{day}</span>
        {dayTasks.length > 0 && (
          <span className={`absolute bottom-2 w-1.5 h-1.5 rounded-full ${
            isSelected 
              ? 'bg-white' 
              : hasCriticalTask 
                ? 'bg-red-500 animate-pulse' 
                : 'bg-blue-400'
          }`} />
        )}
      </button>
    );
  }

  const selectedDayTasks = getTasksForDay(selectedDay);

  return (
    <div className="space-y-6">
      {/* Title */}
      <div>
        <h2 className="text-2xl font-bold tracking-tight text-[#006e2c] dark:text-[#89fa9b] flex items-center gap-2">
          <Calendar className="h-7 w-7" /> Maintenance Calendar
        </h2>
        <p className="text-sm text-gray-500 dark:text-gray-400 mt-1">
          Monitor scheduled discharge cycles, recharge reminders, and battery shelf-life tests.
        </p>
      </div>

      {/* Month Selector bar */}
      <div className="bg-[#f4f3f7] dark:bg-gray-800/60 p-4 rounded-3xl flex flex-col sm:flex-row justify-between items-center gap-4 border border-gray-150 dark:border-gray-800">
        <div className="flex items-center gap-4">
          <button className="p-2 hover:bg-white dark:hover:bg-gray-700 rounded-full transition-colors">
            <ChevronLeft className="h-5 w-5" />
          </button>
          <h3 className="font-bold text-lg text-gray-900 dark:text-white">July 2026</h3>
          <button className="p-2 hover:bg-white dark:hover:bg-gray-700 rounded-full transition-colors">
            <ChevronRight className="h-5 w-5" />
          </button>
        </div>

        <div className="flex gap-2">
          <div className="flex items-center gap-1.5 px-3 py-1 bg-white dark:bg-gray-800 rounded-full border border-gray-150 dark:border-gray-700 text-xs font-semibold">
            <span className="w-2 h-2 rounded-full bg-red-500" />
            <span>Overdue Tasks</span>
          </div>
          <div className="flex items-center gap-1.5 px-3 py-1 bg-white dark:bg-gray-800 rounded-full border border-gray-150 dark:border-gray-700 text-xs font-semibold">
            <span className="w-2 h-2 rounded-full bg-blue-400" />
            <span>Scheduled Cycles</span>
          </div>
        </div>
      </div>

      {/* Calendar Grid Container */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        
        {/* Days calendar cells */}
        <div className="lg:col-span-2 bg-white dark:bg-gray-850 p-6 rounded-3xl border border-gray-100 dark:border-gray-800 shadow-sm">
          <div className="grid grid-cols-7 gap-y-2 text-center text-xs font-bold text-gray-400 uppercase tracking-wider mb-4 font-mono">
            <div>Sun</div>
            <div>Mon</div>
            <div>Tue</div>
            <div>Wed</div>
            <div>Thu</div>
            <div>Fri</div>
            <div>Sat</div>
          </div>

          <div className="grid grid-cols-7 gap-y-1">
            {calendarCells}
          </div>
        </div>

        {/* Selected day task list */}
        <div className="space-y-4">
          <div className="flex justify-between items-center px-1">
            <h4 className="font-bold text-base text-gray-900 dark:text-white">Tasks for July {selectedDay}</h4>
            <span className="text-xs text-gray-400 font-bold">{selectedDayTasks.length} Events</span>
          </div>

          <div className="space-y-3">
            {selectedDayTasks.length === 0 ? (
              <div className="p-8 text-center bg-gray-50 dark:bg-gray-900/30 rounded-3xl border border-dashed border-gray-200 dark:border-gray-800">
                <CheckCircle className="h-8 w-8 text-[#006e2c] mx-auto mb-2 opacity-40" />
                <p className="text-xs font-semibold text-gray-700 dark:text-gray-300">Nothing Needs Attention Today</p>
                <p className="text-[10px] text-gray-400 mt-1">All batteries stored safely inside this grid interval.</p>
              </div>
            ) : (
              selectedDayTasks.map(t => (
                <div 
                  key={t.id} 
                  onClick={() => {
                    if (t.deviceId) {
                      onSelectDevice(t.deviceId);
                    } else {
                      handleToggleTask(t.id);
                    }
                  }}
                  className={`bg-white dark:bg-gray-850 border border-gray-150 dark:border-gray-850 p-4 rounded-2xl flex items-center gap-4 transition-all hover:scale-[1.01] hover:border-[#006e2c]/50 cursor-pointer ${
                    t.completed ? 'opacity-60' : ''
                  }`}
                  title="Click to view and configure device parameters"
                >
                  <div className={`w-10 h-10 rounded-full flex items-center justify-center ${
                    t.completed 
                      ? 'bg-green-100 dark:bg-green-950/20 text-green-600' 
                      : t.type === 'warranty' 
                        ? 'bg-blue-100 dark:bg-blue-950/20 text-blue-600' 
                        : 'bg-red-100 dark:bg-red-950/20 text-red-500'
                  }`}>
                    {t.completed ? (
                      <CheckCircle className="h-5 w-5" />
                    ) : t.type === 'warranty' ? (
                      <Clock className="h-5 w-5" />
                    ) : (
                      <AlertCircle className="h-5 w-5" />
                    )}
                  </div>

                  <div className="flex-grow">
                    <h5 className="text-xs font-bold text-gray-900 dark:text-white leading-tight">{t.title}</h5>
                    <p className="text-[10px] text-gray-500 dark:text-gray-400 mt-0.5">{t.deviceName}</p>
                  </div>

                  <div className="text-right">
                    <span className={`text-[9px] font-extrabold uppercase px-2 py-0.5 rounded-full ${
                      t.completed 
                        ? 'bg-green-50 text-green-700' 
                        : 'bg-red-50 text-red-600 dark:bg-red-950/20'
                    }`}>
                      {t.completed ? 'Done' : 'Critical'}
                    </span>
                  </div>
                </div>
              ))
            )}
          </div>
        </div>

      </div>
    </div>
  );
}
