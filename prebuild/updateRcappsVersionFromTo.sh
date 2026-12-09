#!/usr/bin/env bash
# Copyright Contributors to the GenevaERS Project. SPDX-License-Identifier: Apache-2.0 (c) Copyright IBM Corporation 2023
# 
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
# 
#   http://www.apache.org/licenses/LICENSE-2.0
# 
# Unless required by applicable law or agreed to in writing,
# software distributed under the License is distributed on an
# "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
# KIND, either express or implied.  See the License for the
# specific language governing permissions and limitations
# under the License.
# Update the RCA version across all files that reference it.
# Usage: ./updateRcappsVersionFromTo.sh <old-version> <new-version>
# Example: ./updateRcappsVersionFromTo.sh 4.1.0_RC27 4.1.0_RC28
echo "Updating RCApps version from $1 to $2"

# 1. Update the single source of truth
echo "$2" > RCAPPS_VERSION

# 2. Update the static classpath files (build.properties.base and MANIFEST.MF)
#    configBuild.sh no longer hardcodes the version so does not need updating
sed -i -e "s/rcapps-$1/rcapps-$2/" build.properties.base
sed -i -e "s/rcapps-$1/rcapps-$2/" ../plugins/genevagui/META-INF/MANIFEST.MF

echo "Done. Commit RCAPPS_VERSION, build.properties.base, and MANIFEST.MF."