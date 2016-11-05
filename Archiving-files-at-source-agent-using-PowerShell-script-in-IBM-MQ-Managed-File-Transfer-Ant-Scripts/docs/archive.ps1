#***************************************************************************
#*
#* Copyright (c) IBM Corporation 2016
#* Licensed under the Apache License, Version 2.0 (the "License");
#* you may not use this file except in compliance with the License.
#* You may obtain a copy of the License at
#* http://www.apache.org/licenses/LICENSE-2.0
#* Unless required by applicable law or agreed to in writing, software
#* distributed under the License is distributed on an "AS IS" BASIS,
#* WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
#* See the License for the specific
#* Contributors:
#*  Shashikanth Rao T - Initial Contribution
#*
#***************************************************************************

# Copy passed arguements to local variables. No validation of passed in 
# parameters is done, it's assumed that they are valid.
# Name of the directory from where to archive the files.
$source = $args[0]
# Name of the directory where archived file will be created.
$archive = $args[1]
# Name of the archive file
$Name = $args[2]

# Add Compression assembly to PowerShell environment.
Add-Type -Path "C:\Program Files (x86)\Reference Assemblies\Microsoft\Framework\.NETFramework\v4.5\System.IO.Compression.FileSystem.dll"

# Build complete archive path
$ArchiveFile = Join-Path -Path $archive -ChildPath $Name

MD $archive -EA 0 | Out-Null

# Sanity check
If(Test-path $ArchiveFile) {Remove-item $ArchiveFile}

# Run the command to create archive
[io.compression.zipfile]::CreateFromDirectory($Source, $ArchiveFile)
