# Steps to generate universal static library and framework

**Note:** These build scripts are intended only for publishers who want to
modify and rebuild the Meta Audience Network adapter framework.

## Prerequisites

- Xcode 16.0 or higher
- Deployment target of 15.0 or higher

## Build Instructions

- Dependencies are resolved automatically via Swift Package Manager when
  building the Xcode project.
- To build a framework, select target scheme (Framework). Edit scheme to
  Release OR Build.
- Clean and Run/Archive.

**Note:** New adapter libraries and/or frameworks will be generated in your
Project Directory->Library folder.
