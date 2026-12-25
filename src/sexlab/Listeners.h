#pragma once

// OrgasmStart is about the whole scene, SexLabOrgasm(Separate) about one actor. OStim climaxes one actor at a time, so
// both are sent for every climax, and a script that listens to both would count it twice. SKSE can't tell who listens to
// what, so this reads the event names from the attached scripts' .pex files and stops the OrgasmStart listener of those
// that also know a per-actor event.
namespace Listeners
{
    void StopDuplicates();  // at scene start; runs in the background, once per game load
    void Reset();           // mods register again on load
}
