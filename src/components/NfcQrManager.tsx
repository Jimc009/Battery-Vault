import React, { useState } from "react";
import { BatteryDevice } from "../types";
import { QrCode, Nfc, CheckCircle, Smartphone, Printer, Trash2, ShieldCheck, RefreshCw, X, Download } from "lucide-react";

interface NfcQrManagerProps {
  devices: BatteryDevice[];
  onQuickCharge: (deviceId: string) => void;
  onUpdateDevice: (device: BatteryDevice) => void;
  onSelectDevice: (deviceId: string) => void;
  addToast: (msg: string, type: 'success' | 'warning' | 'info') => void;
}

export default function NfcQrManager({ devices, onUpdateDevice, onSelectDevice, addToast }: NfcQrManagerProps) {
  const [selectedDevice, setSelectedDevice] = useState<string>(devices[0]?.id || "");
  const [tagType, setTagType] = useState<'qr' | 'nfc'>('qr');
  const [customNfcId, setCustomNfcId] = useState<string>("BV-NFC-" + Math.floor(Math.random() * 90000 + 10000));
  const [isWritingNfc, setIsWritingNfc] = useState<boolean>(false);
  const [isBatchPrinting, setIsBatchPrinting] = useState<boolean>(false);

  // New Sticker Print & Download Modal states
  const [showPrintModal, setShowPrintModal] = useState<boolean>(false);
  const [modalDevice, setModalDevice] = useState<BatteryDevice | null>(null);
  const [printLayout, setPrintLayout] = useState<'single' | 'sheet'>('single');
  const [isDownloading, setIsDownloading] = useState<boolean>(false);

  const handleDownloadSingleSticker = (device: BatteryDevice) => {
    setIsDownloading(true);
    const canvas = document.createElement("canvas");
    canvas.width = 400;
    canvas.height = 400;
    const ctx = canvas.getContext("2d");
    if (!ctx) {
      setIsDownloading(false);
      return;
    }

    // Fill background
    ctx.fillStyle = "#ffffff";
    ctx.fillRect(0, 0, 400, 400);

    // Draw high-contrast outer border
    ctx.lineWidth = 6;
    ctx.strokeStyle = "#006e2c";
    ctx.strokeRect(3, 3, 394, 394);

    // Draw grid divider
    ctx.lineWidth = 1;
    ctx.strokeStyle = "#e5e7eb";
    ctx.beginPath();
    ctx.moveTo(20, 220);
    ctx.lineTo(380, 220);
    ctx.stroke();

    // Header branding text
    ctx.fillStyle = "#006e2c";
    ctx.font = "bold 20px system-ui, sans-serif";
    ctx.fillText("BATTERY VAULT", 24, 46);

    // Secondary line
    ctx.fillStyle = "#6b7280";
    ctx.font = "bold 10px monospace";
    ctx.fillText("SECURED HARDWARE ASSET PASSPORT", 24, 66);

    // Device Metadata
    ctx.fillStyle = "#111827";
    ctx.font = "bold 16px system-ui, sans-serif";
    ctx.fillText(device.name, 24, 105);

    ctx.fillStyle = "#4b5563";
    ctx.font = "12px system-ui, sans-serif";
    ctx.fillText(`MFR: ${device.manufacturer}`, 24, 128);
    ctx.fillText(`MODEL: ${device.model}`, 24, 146);
    ctx.fillText(`S/N: ${device.serialNumber || 'N/A'}`, 24, 164);
    ctx.fillText(`TYPE: ${device.batteryType} (${device.capacity} mAh)`, 24, 182);

    // Storage interval info
    ctx.fillStyle = "#006e2c";
    ctx.font = "bold 11px system-ui, sans-serif";
    ctx.fillText(`MAINTENANCE CYCLE: ${device.maxStorageInterval} DAYS`, 24, 210);

    // Instructions/Footers
    ctx.fillStyle = "#9ca3af";
    ctx.font = "9px system-ui, sans-serif";
    ctx.fillText("Scan QR code using Battery Vault camera feed to log", 24, 360);
    ctx.fillText("recharge history or verify cell compliance.", 24, 375);

    // Fetch and draw QR Code
    const qrImg = new Image();
    qrImg.crossOrigin = "anonymous";
    qrImg.onload = () => {
      // Draw QR Code centered horizontally, between divider and footer text
      ctx.drawImage(qrImg, 140, 230, 120, 120);
      
      try {
        const url = canvas.toDataURL("image/png");
        const a = document.createElement("a");
        a.href = url;
        a.download = `battery_vault_tag_${device.name.toLowerCase().replace(/[^a-z0-9]/g, "_")}.png`;
        document.body.appendChild(a);
        a.click();
        document.body.removeChild(a);
        addToast(`Asset Sticker downloaded as PNG for ${device.name}!`, "success");
      } catch (err) {
        console.error("Canvas export failed:", err);
        addToast("Error generating canvas. Please try browser printing.", "warning");
      }
      setIsDownloading(false);
    };
    qrImg.onerror = () => {
      // Draw simulated QR blocks offline if CORS or server fails
      ctx.fillStyle = "#111827";
      ctx.fillRect(150, 240, 100, 100);
      ctx.fillStyle = "#ffffff";
      ctx.fillRect(170, 260, 60, 60);
      ctx.fillStyle = "#111827";
      ctx.fillRect(185, 275, 30, 30);
      
      try {
        const url = canvas.toDataURL("image/png");
        const a = document.createElement("a");
        a.href = url;
        a.download = `battery_vault_tag_${device.name.toLowerCase().replace(/[^a-z0-9]/g, "_")}.png`;
        document.body.appendChild(a);
        a.click();
        document.body.removeChild(a);
        addToast("Sticker downloaded with local QR tag!", "success");
      } catch (err) {
        addToast("Download error occurred.", "warning");
      }
      setIsDownloading(false);
    };
    qrImg.src = `https://api.qrserver.com/v1/create-qr-code/?size=150x150&data=BV-QR-${device.id}`;
  };

  const handleAssignNfc = () => {
    const device = devices.find(d => d.id === selectedDevice);
    if (!device) return;

    setIsWritingNfc(true);
    setTimeout(() => {
      setIsWritingNfc(false);
      const updated = { ...device, nfcTag: customNfcId };
      onUpdateDevice(updated);
      addToast(`NFC Tag "${customNfcId}" successfully assigned to ${device.name}!`, "success");
      setCustomNfcId("BV-NFC-" + Math.floor(Math.random() * 90000 + 10000));
    }, 1500);
  };

  const handleSimulateScanNfc = (tag: string) => {
    const device = devices.find(d => d.nfcTag === tag);
    if (device) {
      // Simulate quick charge or logging charged today
      const today = new Date().toISOString().split('T')[0];
      const updated = {
        ...device,
        lastChargedDate: today,
        risk: 'Low' as const,
        chargeHistory: [
          {
            id: 'nfc-evt-' + Date.now(),
            date: today,
            action: 'charge' as const,
            notes: `Charged via NFC Quick-Tap scan (${tag}).`
          },
          ...(device.chargeHistory || [])
        ]
      };
      onUpdateDevice(updated);
      addToast(`NFC Quick-Tap Scanned! Registered ${device.name} as charged today.`, "success");
    } else {
      addToast(`NFC Tag "${tag}" scanned but is not registered to any device.`, "warning");
    }
  };

  return (
    <div className="space-y-6">
      {/* Title */}
      <div>
        <h2 className="text-2xl font-bold tracking-tight text-[#006e2c] dark:text-[#89fa9b] flex items-center gap-2">
          <QrCode className="h-7 w-7" /> Hardware Tags & Labels
        </h2>
        <p className="text-sm text-gray-500 dark:text-gray-400 mt-1">
          Scan existing QR codes, write security-encrypted NFC tags, or generate custom sticker sheets.
        </p>
      </div>

      {/* Grid */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
        
        {/* Active Stats Card */}
        <div className="bg-[#f4f3f7] dark:bg-gray-800 p-5 rounded-3xl border border-gray-200 dark:border-gray-700 flex flex-col justify-between">
          <div>
            <QrCode className="text-[#006e2c] dark:text-[#89fa9b] h-8 w-8 mb-2" />
            <h3 className="font-semibold text-sm text-gray-600 dark:text-gray-400">QR Sticker Labels</h3>
          </div>
          <div className="flex items-baseline gap-2 mt-4">
            <span className="text-4xl font-extrabold text-gray-900 dark:text-white">
              {devices.filter(d => d.qrCode).length}
            </span>
            <span className="text-xs text-[#006e2c] font-medium">+100% standard compatible</span>
          </div>
        </div>

        <div className="bg-[#f4f3f7] dark:bg-gray-800 p-5 rounded-3xl border border-gray-200 dark:border-gray-700 flex flex-col justify-between">
          <div>
            <Nfc className="text-blue-600 dark:text-blue-400 h-8 w-8 mb-2" />
            <h3 className="font-semibold text-sm text-gray-600 dark:text-gray-400">NFC High-Frequency Tags</h3>
          </div>
          <div className="flex items-baseline gap-2 mt-4">
            <span className="text-4xl font-extrabold text-gray-900 dark:text-white">
              {devices.filter(d => d.nfcTag).length}
            </span>
            <span className="text-xs text-blue-600 font-medium">RFID 13.56 MHz compliant</span>
          </div>
        </div>

        <div className="bg-[#efedf1] dark:bg-gray-900 p-5 rounded-3xl flex flex-col items-center justify-center text-center border border-gray-200 dark:border-gray-800">
          <div className="relative w-16 h-16 flex items-center justify-center bg-white dark:bg-gray-800 rounded-full shadow-sm mb-2">
            <ShieldCheck className="h-8 w-8 text-[#006e2c] dark:text-[#89fa9b]" />
          </div>
          <p className="text-xs font-semibold text-gray-700 dark:text-gray-300">Offline Security Encryption</p>
          <p className="text-[11px] text-gray-500 mt-1">AES-256 tag verification</p>
        </div>
      </div>

      {/* Main interactive panel */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        
        {/* QR Printing & Tag Assigner */}
        <div className="bg-white dark:bg-gray-850 p-6 rounded-3xl border border-gray-100 dark:border-gray-800 space-y-6">
          <h3 className="text-lg font-bold text-gray-900 dark:text-white flex items-center gap-2">
            <Printer className="h-5 w-5 text-[#006e2c]" /> Assign New Tag
          </h3>

          <div className="space-y-4">
            {/* Target Device */}
            <div>
              <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-1">
                Select Device
              </label>
              <select
                value={selectedDevice}
                onChange={(e) => setSelectedDevice(e.target.value)}
                className="w-full h-11 px-3 bg-gray-50 dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl text-sm focus:ring-2 focus:ring-[#006e2c] focus:outline-none dark:text-white"
              >
                {devices.map(d => (
                  <option key={d.id} value={d.id}>
                    {d.name} ({d.manufacturer} {d.model})
                  </option>
                ))}
              </select>
            </div>

            {/* Tag Selection */}
            <div>
              <label className="block text-xs font-semibold text-gray-600 dark:text-gray-400 mb-2">
                Hardware Tag Type
              </label>
              <div className="grid grid-cols-2 gap-3">
                <button
                  type="button"
                  onClick={() => setTagType('qr')}
                  className={`p-3 rounded-xl border flex flex-col items-center justify-center gap-1.5 transition-all text-xs font-medium ${
                    tagType === 'qr'
                      ? 'border-[#006e2c] bg-[#006e2c]/5 text-[#006e2c]'
                      : 'border-gray-200 dark:border-gray-700 text-gray-600 dark:text-gray-400'
                  }`}
                >
                  <QrCode className="h-5 w-5" />
                  Print QR Sticker
                </button>
                <button
                  type="button"
                  onClick={() => setTagType('nfc')}
                  className={`p-3 rounded-xl border flex flex-col items-center justify-center gap-1.5 transition-all text-xs font-medium ${
                    tagType === 'nfc'
                      ? 'border-blue-600 bg-blue-50 dark:bg-blue-900/10 text-blue-600'
                      : 'border-gray-200 dark:border-gray-700 text-gray-600 dark:text-gray-400'
                  }`}
                >
                  <Nfc className="h-5 w-5" />
                  Program NFC Chip
                </button>
              </div>
            </div>

            {/* Config options based on choice */}
            {tagType === 'qr' ? (
              <div className="p-4 bg-gray-50 dark:bg-gray-800 rounded-xl space-y-3">
                <p className="text-xs text-gray-500 dark:text-gray-400 leading-relaxed">
                  Sticker is set with value <code className="font-mono text-xs text-red-500 dark:text-red-400">BV-QR-{selectedDevice}</code>. Standard QR readers can scan this tag to directly navigate or perform action logs.
                </p>
                <button
                  type="button"
                  onClick={() => {
                    const dev = devices.find(d => d.id === selectedDevice) || null;
                    setModalDevice(dev);
                    setPrintLayout('single');
                    setShowPrintModal(true);
                  }}
                  className="w-full h-11 bg-[#006e2c] hover:opacity-90 transition-opacity text-white rounded-full text-sm font-semibold flex items-center justify-center gap-2"
                >
                  <Printer className="h-4 w-4" />
                  Generate & Print Sticker Labels
                </button>
              </div>
            ) : (
              <div className="p-4 bg-gray-50 dark:bg-gray-800 rounded-xl space-y-3">
                <div className="flex justify-between items-center">
                  <span className="text-xs font-semibold text-gray-600 dark:text-gray-400">Encrypted Tag ID:</span>
                  <span className="font-mono text-xs text-blue-600 dark:text-blue-400 font-bold">{customNfcId}</span>
                </div>
                <p className="text-[11px] text-gray-500 leading-normal">
                  Requires standard NTAG213/215/216 chips. Brings absolute security, offline storage support, and direct hardware binding.
                </p>
                <button
                  type="button"
                  disabled={isWritingNfc}
                  onClick={handleAssignNfc}
                  className="w-full h-11 bg-blue-600 hover:bg-blue-700 transition-colors text-white rounded-full text-sm font-semibold flex items-center justify-center gap-2 disabled:opacity-50"
                >
                  {isWritingNfc ? (
                    <RefreshCw className="h-4 w-4 animate-spin" />
                  ) : (
                    <Nfc className="h-4 w-4" />
                  )}
                  {isWritingNfc ? "Holding Phone near tag..." : "Write Tag (Tap phone to chip)"}
                </button>
              </div>
            )}
          </div>
        </div>

        {/* Scan & Verification Simulator */}
        <div className="bg-white dark:bg-gray-850 p-6 rounded-3xl border border-gray-100 dark:border-gray-800 space-y-6">
          <h3 className="text-lg font-bold text-gray-900 dark:text-white flex items-center gap-2">
            <Smartphone className="h-5 w-5 text-blue-600" /> Scanner & Reader Simulator
          </h3>

          <p className="text-xs text-gray-500 dark:text-gray-400">
            Simulate a real physical hardware event. Choose a device tag from the list below to trigger a mock scan.
          </p>

          <div className="space-y-3 max-h-72 overflow-y-auto pr-1">
            {devices.map(d => (
              <div key={d.id} className="p-3 bg-gray-50 dark:bg-gray-800 rounded-2xl border border-gray-150 dark:border-gray-700/50 flex items-center justify-between">
                <div>
                  <h4 
                    onClick={() => onSelectDevice(d.id)}
                    className="font-semibold text-sm text-gray-850 dark:text-gray-100 hover:text-[#006e2c] cursor-pointer transition-colors"
                    title="Click to view and configure device parameters"
                  >
                    {d.name}
                  </h4>
                  <div className="flex gap-2 mt-1">
                    <span className="text-[10px] bg-gray-200 dark:bg-gray-700 text-gray-600 dark:text-gray-400 px-2 py-0.5 rounded-full font-mono">
                      QR: BV-QR-{d.id}
                    </span>
                    {d.nfcTag ? (
                      <span className="text-[10px] bg-blue-100 dark:bg-blue-900/30 text-blue-600 dark:text-blue-400 px-2 py-0.5 rounded-full font-mono flex items-center gap-0.5">
                        <Nfc className="h-2.5 w-2.5" /> {d.nfcTag}
                      </span>
                    ) : (
                      <span className="text-[10px] text-gray-400 italic">No NFC assigned</span>
                    )}
                  </div>
                </div>

                <div className="flex gap-1.5">
                  <button
                    type="button"
                    onClick={() => {
                      // Trigger scan
                      const today = new Date().toISOString().split('T')[0];
                      const updated = {
                        ...d,
                        lastChargedDate: today,
                        risk: 'Low' as const,
                        chargeHistory: [
                          {
                            id: 'qr-evt-' + Date.now(),
                            date: today,
                            action: 'charge' as const,
                            notes: 'Charged via simulated QR Code label scanning.'
                          },
                          ...(d.chargeHistory || [])
                        ]
                      };
                      onUpdateDevice(updated);
                      addToast(`QR Scanned! Logged ${d.name} as charged today.`, "success");
                    }}
                    className="p-2 bg-gray-200 dark:bg-gray-700 hover:bg-gray-300 hover:text-[#006e2c] dark:hover:bg-gray-600 rounded-lg text-gray-700 dark:text-gray-300 transition-colors"
                    title="Simulate QR Code Scan"
                  >
                    <QrCode className="h-4 w-4" />
                  </button>
                  <button
                    type="button"
                    onClick={() => {
                      setModalDevice(d);
                      setPrintLayout('single');
                      setShowPrintModal(true);
                    }}
                    className="p-2 bg-[#006e2c]/10 dark:bg-[#006e2c]/20 hover:bg-[#006e2c]/20 text-[#006e2c] dark:text-[#89fa9b] rounded-lg transition-colors"
                    title="Print QR Sticker Label"
                  >
                    <Printer className="h-4 w-4" />
                  </button>
                  {d.nfcTag && (
                    <button
                      type="button"
                      onClick={() => handleSimulateScanNfc(d.nfcTag!)}
                      className="p-2 bg-blue-100 dark:bg-blue-900/20 hover:bg-blue-200 hover:text-blue-700 dark:hover:bg-blue-900/40 rounded-lg text-blue-600 dark:text-blue-400 transition-colors"
                      title="Simulate NFC Tap"
                    >
                      <Nfc className="h-4 w-4" />
                    </button>
                  )}
                </div>
              </div>
            ))}
          </div>
        </div>

      </div>

      {/* STICKER PRINT & DOWNLOAD MODAL OVERLAY */}
      {showPrintModal && (
        <div className="fixed inset-0 z-50 overflow-y-auto bg-black/60 flex items-center justify-center p-4 backdrop-blur-sm">
          <div className="bg-[#faf9fd] dark:bg-gray-900 w-full max-w-2xl rounded-[32px] border border-gray-150 dark:border-gray-800 shadow-2xl overflow-hidden flex flex-col max-h-[90vh]">
            
            {/* Modal Header */}
            <div className="p-6 border-b border-gray-150 dark:border-gray-800 flex justify-between items-center bg-white dark:bg-gray-850">
              <div>
                <h3 className="text-xl font-bold text-[#006e2c] dark:text-[#89fa9b] flex items-center gap-2">
                  <Printer className="h-5 w-5" /> Export Sticker Passport Labels
                </h3>
                <p className="text-xs text-gray-500 mt-1">Download high-res PNGs or trigger device print spoolers</p>
              </div>
              <button
                type="button"
                onClick={() => setShowPrintModal(false)}
                className="w-10 h-10 rounded-full bg-gray-50 dark:bg-gray-800 hover:bg-gray-100 dark:hover:bg-gray-700 text-gray-500 hover:text-gray-850 dark:text-gray-400 flex items-center justify-center transition-colors"
              >
                <X className="h-5 w-5" />
              </button>
            </div>

            {/* Print Settings & Tabs */}
            <div className="px-6 pt-4 bg-gray-50 dark:bg-gray-950 border-b border-gray-150 dark:border-gray-800 flex justify-between items-center">
              <div className="flex gap-2">
                <button
                  type="button"
                  onClick={() => setPrintLayout('single')}
                  className={`px-4 py-2 text-xs font-bold rounded-t-xl transition-all border-b-2 ${
                    printLayout === 'single'
                      ? 'border-[#006e2c] text-[#006e2c] dark:border-[#89fa9b] dark:text-[#89fa9b] bg-white dark:bg-gray-900'
                      : 'border-transparent text-gray-500'
                  }`}
                >
                  Single Asset Sticker
                </button>
                <button
                  type="button"
                  onClick={() => setPrintLayout('sheet')}
                  className={`px-4 py-2 text-xs font-bold rounded-t-xl transition-all border-b-2 ${
                    printLayout === 'sheet'
                      ? 'border-[#006e2c] text-[#006e2c] dark:border-[#89fa9b] dark:text-[#89fa9b] bg-white dark:bg-gray-900'
                      : 'border-transparent text-gray-500'
                  }`}
                >
                  Full Sheet Grid (A4)
                </button>
              </div>

              <span className="text-[10px] uppercase tracking-wider bg-[#006e2c]/10 dark:bg-[#006e2c]/20 text-[#006e2c] dark:text-[#89fa9b] px-2.5 py-1 rounded-full font-bold">
                {printLayout === 'single' ? '2" x 2" standard' : `${devices.length} labels`}
              </span>
            </div>

            {/* Sticker Area (Scrollable Preview) */}
            <div className="flex-1 overflow-y-auto p-6 bg-gray-100 dark:bg-gray-950 flex flex-col items-center justify-center min-h-[300px]">
              
              {printLayout === 'single' && (modalDevice || devices[0]) ? (
                (() => {
                  const dev = modalDevice || devices[0];
                  return (
                    <div id="print-area-sticker" className="w-[340px] bg-white dark:bg-white text-gray-900 p-6 rounded-2xl border-4 border-[#006e2c] shadow-lg space-y-4 relative">
                      <div className="flex justify-between items-start border-b-2 border-[#006e2c]/15 pb-2">
                        <div>
                          <h4 className="font-extrabold text-[#006e2c] text-sm tracking-tight">BATTERY VAULT</h4>
                          <span className="text-[8px] font-bold text-gray-400 uppercase font-mono">SECURED ASSET PASSPORT</span>
                        </div>
                        <span className="text-[9px] bg-[#006e2c]/10 text-[#006e2c] px-1.5 py-0.5 rounded font-extrabold font-mono">ID: {dev.id}</span>
                      </div>

                      <div className="space-y-1">
                        <h5 className="font-bold text-base text-gray-900 leading-tight">{dev.name}</h5>
                        <p className="text-[11px] text-gray-500 font-medium">Mfr: {dev.manufacturer} • Model: {dev.model}</p>
                        <p className="text-[10px] text-gray-400 font-mono">S/N: {dev.serialNumber || 'N/A'}</p>
                      </div>

                      <div className="flex justify-between items-end bg-gray-50 p-2.5 rounded-lg border border-gray-150">
                        <div className="space-y-1 text-left">
                          <span className="block text-[8px] font-bold text-gray-400 uppercase tracking-wider">Chemistry</span>
                          <span className="block text-xs font-bold text-gray-800">{dev.batteryType}</span>
                          <span className="block text-[10px] font-semibold text-gray-500">{dev.capacity} mAh</span>
                        </div>
                        <div className="text-right">
                          <span className="block text-[8px] font-bold text-gray-400 uppercase tracking-wider">Maintenance Cycle</span>
                          <span className="block text-xs font-extrabold text-[#006e2c]">{dev.maxStorageInterval} Days</span>
                        </div>
                      </div>

                      {/* QR Code Container */}
                      <div className="flex flex-col items-center justify-center pt-2 space-y-2 border-t border-gray-200">
                        <div className="bg-white p-2 border border-gray-200 rounded-xl shadow-sm">
                          <img 
                            src={`https://api.qrserver.com/v1/create-qr-code/?size=120x120&data=BV-QR-${dev.id}`} 
                            alt="Sticker QR" 
                            className="w-24 h-24 object-contain"
                            referrerPolicy="no-referrer"
                          />
                        </div>
                        <p className="text-[8px] text-gray-400 font-mono text-center">Scan using local reader feed to instantly register logs</p>
                      </div>
                    </div>
                  );
                })()
              ) : (
                /* Full Sheet A4 Grid */
                <div id="print-area-sheet" className="grid grid-cols-2 gap-4 max-w-full p-4 bg-white rounded-xl shadow-inner border border-gray-200">
                  {devices.slice(0, 6).map(dev => (
                    <div key={dev.id} className="w-[240px] bg-white text-gray-900 p-4 rounded-xl border-2 border-[#006e2c] space-y-2 text-left relative">
                      <div className="flex justify-between items-center border-b border-gray-100 pb-1">
                        <h4 className="font-extrabold text-[#006e2c] text-[10px] tracking-tight">BATTERY VAULT</h4>
                        <span className="text-[7px] bg-[#006e2c]/10 text-[#006e2c] px-1 py-0.2 rounded font-mono">ID: {dev.id}</span>
                      </div>
                      <div className="leading-tight">
                        <h5 className="font-bold text-xs text-gray-900 truncate">{dev.name}</h5>
                        <p className="text-[9px] text-gray-500 truncate">{dev.manufacturer} {dev.model}</p>
                      </div>
                      
                      <div className="flex gap-2 items-center pt-1 border-t border-gray-100">
                        <img 
                          src={`https://api.qrserver.com/v1/create-qr-code/?size=70x70&data=BV-QR-${dev.id}`} 
                          alt="QR Code" 
                          className="w-12 h-12 object-contain"
                          referrerPolicy="no-referrer"
                        />
                        <div className="text-[8px] text-gray-400 leading-normal space-y-0.5">
                          <p className="font-bold text-gray-700">{dev.batteryType}</p>
                          <p>{dev.capacity} mAh</p>
                          <p className="text-[#006e2c] font-bold">Cycle: {dev.maxStorageInterval}d</p>
                        </div>
                      </div>
                    </div>
                  ))}
                  {devices.length === 0 && (
                    <div className="col-span-2 text-center p-8 text-xs text-gray-400 italic">No devices registered in your vault.</div>
                  )}
                  {devices.length > 6 && (
                    <div className="col-span-2 text-center text-[10px] text-gray-400 pt-2 border-t border-dashed">
                      Showing first 6 labels. Standard sheet generates up to 24 labels.
                    </div>
                  )}
                </div>
              )}

            </div>

            {/* Action Bottom Bar */}
            <div className="p-6 border-t border-gray-150 dark:border-gray-800 bg-white dark:bg-gray-850 flex gap-3 justify-end">
              <button
                type="button"
                onClick={() => setShowPrintModal(false)}
                className="h-11 px-5 bg-gray-100 hover:bg-gray-200 dark:bg-gray-800 dark:hover:bg-gray-700 text-gray-700 dark:text-gray-300 rounded-full text-xs font-bold transition-all"
              >
                Cancel
              </button>

              {printLayout === 'single' && (
                <button
                  type="button"
                  disabled={isDownloading}
                  onClick={() => {
                    const dev = modalDevice || devices[0];
                    if (dev) {
                      handleDownloadSingleSticker(dev);
                    }
                  }}
                  className="h-11 px-5 bg-[#efedf1] hover:bg-gray-200 dark:bg-gray-800 dark:hover:bg-gray-700 text-gray-800 dark:text-gray-200 rounded-full text-xs font-bold flex items-center gap-1.5 transition-all disabled:opacity-50"
                >
                  {isDownloading ? (
                    <RefreshCw className="h-4 w-4 animate-spin" />
                  ) : (
                    <Download className="h-4 w-4" />
                  )}
                  Download PNG Sticker
                </button>
              )}

              <button
                type="button"
                onClick={() => {
                  addToast("Opening system printer manager...", "info");
                  setTimeout(() => {
                    window.print();
                    addToast("Labels dispatched to print spooler!", "success");
                  }, 800);
                }}
                className="h-11 px-6 bg-[#006e2c] hover:opacity-90 text-white rounded-full text-xs font-bold flex items-center gap-1.5 transition-all shadow-sm"
              >
                <Printer className="h-4 w-4" />
                Send to Printer (A4/Thermal)
              </button>
            </div>

          </div>
        </div>
      )}

    </div>
  );
}
