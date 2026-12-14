# Windows Application Manager

WAM is an INI-driven NSIS toolkit for building portable workflows, automating application deployment and launching. For preparing Windows see [Windows Provisioning Toolkit](https://github.com/konskarz/wpt).

## Getting Started

- Download WAM from the [releases page](https://github.com/konskarz/wam/releases).
- Run any executable. On first launch, it automatically generates an INI file in the same folder. Each INI contains inline documentation describing all properties and options: [pai.ini](resources/pai.ini), [pal.ini](resources/pal.ini).
- Edit the INI to configure applications to install or launch, define download URLs or offline sources, adjust paths, environment variables, and runtime behavior.
- Use anywhere. Each tool is fully self-contained – just the executable and its INI.

## Features

### Shared

- Support basic command-line options for controlling installer/launcher behavior.
- Recognize system and WAM-specific environment variables for portable paths and commands.
- Can run silently or interactively.
- Can run with elevated privileges when required.
- NSIS-based interface for app lists and live logging.

### PAI

- Installs applications, skipping any already installed.
- Can fetch sources from URLs or use pre-downloaded offline files.
- Can replace existing source files, skipping any that are missing.
- Handles archive extraction, directory renaming, and multi-step execution pipelines for general-purpose automation.
- Supports batch processing via INI sections.
- Supports multi-select app lists.
- Can replace program directories/files, skipping any that are not missing.
- Uses 7za.exe from 7-Zip (GNU LGPL): [7-zip.org](https://www.7-zip.org/).

### PAL

- Launches one application per execution.
- Can fall back to installer if the executable is missing.
- Supports passing command-line arguments to launched applications, environment variable modification, and path adjustments.
- Can monitor and restore local files, directories, and registry keys.
- Can apply program settings and use a temporary directory.
- Supports semi-portable mode: applies settings only if missing and skips local state monitoring/restoration.
- Supports pre- and post-execution hooks.

## Interface

While WAM is designed to run silently, each tool also provides a simple NSIS-based interface for interactive use and live logging, which can help troubleshoot INI configuration or app behavior. Selection: PAI allows multi-select, PAL – single-select.

### Components

```
+--------------------------------------------------+
| Portable Applications Launcher/Installer         |
+--------------------------------------------------+
| C:\Path\To\Tools                                 |
+--------------------------------------------------+
|                     +--------------------------+ |
| Applications:       | [ ] Git                  | |
|                     | [x] 7-Zip                | |
|                     | [ ] Node.js              | |
|                     | [ ] Visual Studio Code   | |
|                     +--------------------------+ |
+--------------------------------------------------+
| [Cancel]                               [Install] |
+--------------------------------------------------+
```

### Finish

```
+--------------------------------------------------+
| Portable Applications Launcher/Installer         |
+--------------------------------------------------+
| Execute: "C:\Path\To\Tool\executable.exe ..."    |
+--------------------------------------------------+
| [########----]                                   |
+--------------------------------------------------+
| Installing 7-Zip...                              |
| Download complete                                |
| Extracting files...                              |
| Installation complete                            |
+--------------------------------------------------+
| [Cancel]                                 [Close] |
+--------------------------------------------------+
```

## Workflows

### Integration

```mermaid
graph LR
    subgraph WAM
        pal{{PAL: runtime engine}}
        pai{{PAI: deployment engine}}
    end
    subgraph apps[Apps]
        launcher{{Launcher}}
        filemgr{{File Manager}}
        editor{{Editor}}
    end
    subgraph Cloud
        remotes([Remote binaries])
    end
    OS --> pal --> launcher
    pal --> pai --> apps
    pai <-.-> remotes
    launcher --> pal --> filemgr
    filemgr --> pal --> editor
```

- OS autostart triggers PAL to invoke Launcher, which can invoke PAL to launch File Manager.
- PAL can trigger PAI to install a portable application if the executable is missing.
- PAI manages portable applications, installing or replacing them from available local or remote sources.
- File Manager can trigger PAL to launch Editor and pass it the file path.

### Workspace

```mermaid
graph LR
    subgraph Cloud
        remotevcs([Remote VCS: code repos])
        cloudstorage([Cloud Storage: private data])
    end
    subgraph Workstation
        subgraph Data
            Projects
            Tools
        end
        subgraph Apps
            sync{{Local Sync: selective sync}}
            editor{{Editor}}
        end
        editor --> Projects & Tools
        sync -.-> Projects & Tools
    end
    Projects --> remotevcs
    Projects & Tools --> cloudstorage
```

- Projects are stored locally and version-controlled via Remote VCS.
- Local Sync coordinates local directories and Cloud Storage.
- Editor modifies project files and environment configurations.

> See how WAM fits into the [Personal Computing Method](pcm.md).
