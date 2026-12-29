// Thin ink custom icons. Filled regions use the secondary gold of the
// shop, all Latin-less silhouettes fit the same 32-unit square.
const inkPaths={
    rotate:'<rect x="4" y="9" width="24" height="14" rx="3"/><path d="M24 15v2M10 5a12 12 0 0 1 13 1m-1-4 2 4-5 1M22 27a12 12 0 0 1-13-1m1 4-2-4 5-1"/>',
    bell:'<path d="M12 7a4 4 0 0 1 8 0m-5 19c1 3 4 2 5 0"/><path class="fill" d="M4 24c3-4 4-5 4-10 0-10 16-10 16 0 0 5 1 6 4 10-8 2-16 2-24 0Z"/><path d="M8 19q8 2 17 0M12 13q.4-2 2-2"/>',
    wheat:'<path d="M4 29 28 4M16 16C8 13 11 8 12 6c3 2 6 6 4 10Zm-6 6c-6-1-7-6-6-9 4 .2 7 5 6 9Zm6-6c2 5 8 4 11 3-2-4-7-6-11-3Zm-6 6c3 6 7 5 11 4-3-5-7-6-11-4Z"/><path class="fill" d="M20 12c-1-6 3-9 8-9 0 5-3 10-8 9Z"/>',
    bag:'<path d="M6 10c0-9 20-9 20 0l2 14c1 5-25 5-24 0ZM5 10h22M11 9V6m10 3V6"/><path class="fill" d="M10 19h12v6H10zm4-8h4v5h-4z"/>',
    coin:'<circle cx="16" cy="16" r="12.5" class="fill"/><path d="M12 12l7-1 2 7-7 2Zm-5 3q0-6 7-8m4 18q6-1 7-7"/>',
    shell:'<path class="fill" d="M12 27 3 15C0 10 3 8 6 8Q7 3 12 5q4-5 8 0 5-2 6 3 6 0 3 7l-9 12Z"/><path d="M10 27h12m-9-6L7 10m8 10L13 7m4 13 2-13m0 14 6-11"/>',
    fruit:'<path class="fill" d="M17 12C7 5 2 14 5 22c3 9 20 9 22-2 2-7-4-13-10-8Z"/><path d="M17 12C17 6 21 6 22 3M17 10Q15 2 6 4c1 4 5 6 11 6Zm1 5q5 3 2 9"/>',
    dough:'<path class="fill" d="M3 22c0-7 5-15 13-15 11 0 14 11 13 15s-7 4-13 4-13-1-13-4Z"/><path d="M9 16q2-4 6-5m5 5h.4m2 3h.3"/>',
    pie:'<path class="fill" d="M3 18q0-11 13-11 12 0 13 11l-3 7q-10 4-20 0Z"/><path d="M4 19q12 5 24 0M9 19l9-11m-3 13 9-11m-1 9L13 8m4 13-9-10"/>',
    roll:'<path class="fill" d="M3 16q1-11 14-10 12 0 12 12 1 11-13 9Q1 27 3 16Z"/><path d="M5 12c0 12 24 13 21 2C24 5 7 8 10 15c2 4 12 3 10-1q-1-2-4-1M9 21v4m14-3v4"/>',
    map:'<path d="m3 8 9-4 9 4 8-4v20l-8 4-9-4-9 4Zm9-4v6m0 7v7m9-16v3m0 11v6"/><path class="fill" d="M25 14c0 3-5 8-5 8s-5-5-5-8a5 5 0 0 1 10 0Z"/><circle cx="20" cy="14" r="1"/><path d="M6 18l2-1m2-3 1-1"/>',
    book:'<path d="M3 6q8-2 13 2 5-4 13-2v20q-6-2-13 2-6-4-13-2Zm13 2v20M7 12h4m-4 5h5m9-4h4"/><path class="fill" d="M22 6V3h4v14l-2-2-2 2Z"/>',
    sun:'<circle class="fill" cx="16" cy="16" r="6.5"/><path d="M16 2v3m0 22v3M2 16h3m22 0h3M6 6l2 2m16 16 2 2M6 26l2-2M24 8l2-2"/>',
    wind:'<path d="M2 17h22c8 0 6-11 0-9q-4 1-3 4m-18 0h10c5 0 4-8 0-8q-4 0-4 4M7 22h12c4 0 5 6 0 6q-2 0-3-2"/>',
    fly:'<path d="M17 7l1-3m-3 13-2 9q-1 5-5 3-3-1-2-4"/><path class="fill" d="M2 15C7 0 31 5 29 21q-4-6-9-2-3-5-9-2-3-5-9-2Z"/><path d="M11 17q2-8 7-10 4 3 2 12"/>',
    compass:'<circle cx="16" cy="16" r="12.4"/><path class="fill" d="m22 8-3 11-10 5 3-11Z"/><path d="m12 13 7 6"/>',
    go:'<path d="m11 6 10 10-10 10" stroke-width="3"/>',
    back:'<path d="m19 6-10 10 10 10M10 16h17" stroke-width="2.8"/>',
    close:'<path d="m7 7 18 18M7 25 25 7" stroke-width="2.8"/>',
    plus:'<path d="M16 5v22M5 16h22" stroke-width="3"/>',
    minus:'<path d="M5 16h22" stroke-width="3"/>',
    yes:'<path d="m4 16 8 8L28 7" stroke-width="3"/>',
    again:'<path d="M5 11a12 12 0 1 1 0 10m0-18v8h8"/>',
    mute:'<path d="M14 4 7 11H3v10h4l7 7Zm7 8 8 8m0-8-8 8"/>',
    sound:'<path d="M14 4 7 11H3v10h4l7 7Zm6 7q6 5 0 10m4-15q10 10 0 20"/>',
    flame:'<path class="fill" d="M13 2q3 7-4 12l-1-5C0 19 6 29 16 29c9 0 15-8 10-18l-3 5C22 10 20 4 13 2Z"/><path d="M14 28q-5-4 1-10 7 6 3 10"/>',
    seed:'<path d="M5 28c4-13 11-15 17-19M9 23C23 24 29 17 28 3 15 4 4 9 9 23Z"/><path d="m13 17 .5-5M16 15l5 1"/>',
    heart:'<path class="fill" d="M16 28C-13 10 10 0 16 10c6-10 29 0 0 18Z"/>',
    pin:'<path class="fill" d="M27 13c0 6-11 16-11 16S5 19 5 13a11 11 0 1 1 22 0Z"/><circle cx="16" cy="13" r="4"/>',
    mail:'<rect x="3" y="7" width="26" height="19" rx="3"/><path d="m4 10 12 9 12-9M5 25l8-8m6 0 8 8"/>',
    time:'<circle cx="16" cy="16" r="12"/><path d="M16 8v8l5 3"/>',
    boat:'<path class="fill" d="M3 19 29 18l-5 8H8Z"/><path d="M15 18V3L5 15h10m4-10v9h8Zm-15 24q3-3 6 0 3-3 6 0 3-3 6 0 3-3 6 0"/>',
    cat:'<path d="M5 14 4 4l8 5q4-1 8 0l8-5-1 10c7 18-29 18-22 0Z"/><path d="M10 15v2m12-2v2m-8 3h4l-2 2zM3 19l4 1m18 0 4-1"/>',
    home:'<path d="M2 16 16 4l14 12m-24-3v14h20V13M13 26v-7h6v7"/>',
    star:'<path class="fill" d="m16 3 4 8 9 1-6 7 1 9-8-4-8 4 1-9-6-7 9-1Z"/>',
    wrench:'<path d="M5 24 17 12a8 8 0 0 1 9-9l-5 5 3 3 5-5a8 8 0 0 1-9 9L8 28q-6 1-3-4Z"/>',
    bike:'<circle cx="8" cy="21" r="5.8"/><circle cx="24" cy="21" r="5.8"/><path d="M24 21 20 7h5M8 21l6-10 3 10H8Zm9 0L21 11h-9m-1-3h5"/>',
    ticket:'<path d="m3 11 24-6 1 5a4 4 0 0 0 2 8l1 4-24 6-1-5a4 4 0 0 0-2-8zm16-1 1 3m1 4 1 3m-10-5 3 1 1 3-4 1-2-3Z"/>',
    note:'<path d="M5 4h22v24H5Zm5 6h12m-12 6h5m-5 6h5"/><circle cx="22" cy="21" r="2.6" class="fill"/>'
};
function icon(name,alt=""){
    return '<svg class="symbol '+alt+'" viewBox="0 0 32 32" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">'+(inkPaths[name]||inkPaths.star)+'</svg>';
}
function escapeText(v){
    return String(v).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;');
}
function keyButton(id,label,art="",classes="",attrs=""){
    return '<button type="button" data-id="'+id+'" class="'+classes+'" '+attrs+'>'+(art?icon(art):"")+label+'</button>';
}
function roundButton(id,art,name,classes=""){
    return keyButton(id,"",art,"round "+classes,'aria-label="'+escapeText(name)+'" title="'+escapeText(name)+'"');
}
function action(id,label,art="",extra=""){
    return keyButton(id,label,art,"primary "+extra);
}
function homeButton(label="回到小镇"){
    return roundButton("leave","back",label,"back");
}
