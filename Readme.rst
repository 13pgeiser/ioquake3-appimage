ioquake3 appimage for x86_64
############################

:date: 2020-07-23 14:00
:modified: 2026-12-23 00:00
:tags: ioquake3, quake3
:authors: Pascal Geiser
:summary: Creating an appimage for ioquake3

.. contents::

|

.. raw:: html

	<i class="fa fa-github" aria-hidden="true"></i>&nbsp;<a href="https://github.com/13pgeiser/ioquake3-appimage">repository: ioquake3-appimage</a>

|

ioquake3 AppImage
*****************

`ioQuake3 <https://github.com/ioquake/ioq3>`__ is a community effort to continue to maintain and improve
the source code of Quake3 released under the Gnu General Public license by ID software.

`AppImage <https://appimage.org/>`__ is a packaging solution for linux applications, similar to
`Snap <https://snapcraft.io/>`__ or `Flatpak <https://flatpak.org/>`__

Quake 3 Arena: (C) Copyright (C) 1999-2005 Id Software, Inc.
Do not make illegal copies of the game!

The GitHub release contains these files:

 * ``ioquake3.tgz`` - the ready-to-use game directory: the AppImage
   (client ``ioquake3`` and dedicated server ``ioq3ded``) plus the game
   data (``baseq3/`` and ``missionpack/`` with the ``pak*.pk3`` files,
   including the freely distributable ``pak0.pk3`` demo data). Keep the
   ``ioquake3/`` directory intact and run
   ``ioquake3/ioquake3-x86_64.AppImage``. The AppImage looks for the game
   data next to itself, so the AppImage and its data can be moved around
   together.
 * ``quake3-latest-pk3s.zip`` - the freely distributable ioquake3 pk3 files
   on their own (only needed if you want to replace the bundled data)
 * ``linuxq3ademo-1.11-6.x86.gz.sh`` - the official id Software demo
   (only needed if you want to extract ``pak0.pk3`` from your own demo
   installation)

To use it:
 * Read and accept ID software `eula <https://github.com/13pgeiser/ioquake3-appimage/blob/master/eula.txt>`__
 * Download the latest ``ioquake3.tgz`` in the `releases <https://github.com/13pgeiser/ioquake3-appimage/releases>`__
   and unpack it.
 * Optionally overwrite the ``pak0.pk3`` file in the *baseq3* folder with the one
   of your original installation CD.

**The first time, start the application in a terminal in order to accept the
EULA of ID software.**

Run the dedicated server from inside the ``ioquake3/`` directory with::

    ./ioquake3-x86_64.AppImage server

Internals
=========

`bash-scripts <https://github.com/13pgeiser/bash-scripts>`__ (a git submodule)
provides the helpers used by `build.sh <https://github.com/13pgeiser/ioquake3-appimage/blob/master/build.sh>`__.
Docker is used to have a simple, yet consistent build environment.

``build.sh`` does the following steps:
 * Initialization of the git submodules
 * Shell script linting (shfmt / shellcheck)
 * Clone of the ioq3 git repository (https://github.com/ioquake/ioq3) if not present
 * Generation of the Dockerfile (based on debian:trixie-slim) in ``docker/``
 * Docker image build and ioq3 compilation via cmake
 * Assembly of the AppDir with the client, the dedicated server, the runtime
   libraries and the EULA, and packaging with appimagetool using the AppImage
   type2 runtime
 * Download of the ioquake3 pk3 files (https://files.ioquake3.org/quake3-latest-pk3s.zip)
 * Download of the official id Software demo and extraction of its ``pak0.pk3``
 * Packaging of everything in a unified tarball in ``release/``

``clean.sh`` removes all generated files (``ioq3/``, ``docker/``, ``release/``).

Releases are built and published automatically by the
`GitHub Actions <https://github.com/13pgeiser/ioquake3-appimage/actions>`__
workflow ``.github/workflows/publish.yml`` whenever a new tag is pushed.
