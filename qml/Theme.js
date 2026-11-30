.pragma library

const background = "#000000"
const panel = "#010e15"
const comb = "#1c000e"
const line = "#38001d"
const wax = "#67003a"
const petrol = "#014463"
const key = "#5b9cc4"
const muted = "#97b4d3"
const magenta = "#e20074"
const text = "#eceff9"
const rose = "#e89bc2"
const ash = "#a2a2ad"
const other = "#7a7a85"
const ok = "#3fa34d"
const warn = "#f4b400"
const error = "#e8453c"
const veil = "#cc000000"
const displayFont = "Russo One"
const palette = [magenta, warn, key, rose, ok, muted]
// Use the protocol names emitted by Mobile, without changing its port classification.
const serviceColors = {
    SSH: magenta, TELNET: magenta, ANDROID: magenta,
    HTTP: key, HTTPS: key, FTP: text, SMB: text, RDP: rose, VNC: rose,
    DATABASE: warn, REDIS: warn, MEDICAL: ok, PRINTER: ok,
    EMAIL: "#a77cff", DNS: "#35c8bc", SNMP: "#35c8bc", VOIP: "#65b7f0"
}
function serviceColor(protocol) {
    const name = String(protocol || "").split(" / ")[0]
    return Object.prototype.hasOwnProperty.call(serviceColors, name) ? serviceColors[name] : other
}
const known = {"cowrie": palette[0], "dionaea": palette[1], "tanner": palette[2], "honeytrap": palette[3]}

function honeypotColor(name) {
    const key = String(name || "").toLowerCase()
    if (known[key])
        return known[key]
    let hash = 0
    for (let i = 0; i < key.length; ++i)
        hash = (hash * 31 + key.charCodeAt(i)) >>> 0
    return palette[hash % palette.length]
}

function count(value, compact) {
    if (typeof value !== "number" || !isFinite(value))
        return "--"
    if (!compact)
        return value.toLocaleString(Qt.locale("en_US"), "f", 0)
    for (const entry of [[1000000, "M"], [1000, "K"]]) {
        if (value >= entry[0]) {
            const rounded = Number((value / entry[0]).toFixed(value < entry[0] * 10 ? 1 : 0))
            return rounded === 1000 && entry[1] === "K" ? "1M" : rounded + entry[1]
        }
    }
    return String(value)
}

function time(timestamp) {
    return new Date(timestamp).toLocaleTimeString(Qt.locale("en_GB"), "HH:mm:ss")
}

function timestamp(value) {
    return new Date(value).toLocaleString(Qt.locale("en_GB"), "yyyy-MM-dd HH:mm:ss t")
}

function service(event) {
    const port = detail(event, "Port")
    return (port ? port + " / " : "") + (event.protocol || "Unknown")
}

function coordinates(event) {
    if (typeof event.latitude !== "number" || typeof event.longitude !== "number")
        return "Unknown"
    return Math.abs(event.latitude).toFixed(2) + "° " + (event.latitude < 0 ? "S" : "N")
           + " / " + Math.abs(event.longitude).toFixed(2) + "° " + (event.longitude < 0 ? "W" : "E")
}

function detail(event, label) {
    if (!event || !event.details)
        return ""
    for (const row of event.details)
        if (row.label === label)
            return row.value
    return ""
}
