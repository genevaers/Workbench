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
#build the properties file
#and copy the DB2 jars to the WE lib if needed

# Read the required RCA version from the single source of truth.
# To update: change prebuild/RCAPPS_VERSION then run prebuild/updateRcappsVersionFromTo.sh
RCAPPS_VER=$(cat prebuild/RCAPPS_VERSION)
RCAPPS_JAR="rcapps-${RCAPPS_VER}-jar-with-dependencies.jar"
echo "RCA version pinned to: ${RCAPPS_VER}"

# Cross-check: warn if the local RCA repo has a different version built
RCA_POM="../Run-Control-Apps/pom.xml"
if [[ -f "${RCA_POM}" ]]; then
    RCA_REPO_VER=$(grep -m1 '<revision>' "${RCA_POM}" | sed 's/.*<revision>\(.*\)<\/revision>.*/\1/' | tr -d '[:space:]')
    if [[ "${RCA_REPO_VER}" != "${RCAPPS_VER}" ]]; then
        echo "************************************************************"
        echo "WARNING: RCA version mismatch!"
        echo "  Workbench expects : ${RCAPPS_VER}"
        echo "  Local RCA repo has: ${RCA_REPO_VER}"
        echo "  Run prebuild/updateRcappsVersionFromTo.sh ${RCAPPS_VER} ${RCA_REPO_VER}"
        echo "  to upgrade, or set GERS_RUNCONTROL_TAG to override."
        echo "************************************************************"
    else
        echo "RCA version check OK: local repo matches ${RCAPPS_VER}"
    fi
else
    echo "WARNING: RCA repo not found at ${RCA_POM} - version cross-check skipped"
fi

GENEVAGUI="plugins/genevagui"
rm $GENEVAGUI/build.properties
rm -rf $GENEVAGUI/lib
echo "mkdir $GENEVAGUI/lib"
mkdir $GENEVAGUI/lib
cat prebuild/build.properties.base > $GENEVAGUI/build.properties
if [[ ! -z "$GERS_JARS" ]]; then
    echo "Including Db2 jars from $GERS_JARS"
    cat prebuild/build.properties.db2 >> $GENEVAGUI/build.properties
    cp $GERS_JARS/db2jcc4.jar $GENEVAGUI/lib/
    cp $GERS_JARS/db2jcc_license_cu.jar $GENEVAGUI/lib/
    cp $GERS_JARS/db2jcc_license_cisuz.jar $GENEVAGUI/lib/
else
    echo "*******************************"
    echo "Building a Postgres only version"
    echo "*******************************"
fi
echo "Copy the appchooser"
cp ../Run-Control-Apps/RCApps/target/${RCAPPS_JAR} $GENEVAGUI/lib/
cat prebuild/build.properties.end >> $GENEVAGUI/build.properties
