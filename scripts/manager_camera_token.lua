--
-- OSE drops the CoreRPG link from charsheet.token3Dflat to the combat tracker.
-- Camera View reads that field from the tracker entry when the map token is created
-- (CombatManager.addTokenFromCT -> Token.addToken asset3Dflat -> prototype3Dflat).
--

local bAdding = false;
local bRefresh = false;
local tApplied = {};

local fAddTokenFromCT;

function onInit()
	fAddTokenFromCT = CombatManager.addTokenFromCT;
	CombatManager.addTokenFromCT = addTokenFromCT;
end

function onTabletopInit()
	if not Session.IsHost then
		return;
	end

	CombatManager.addAllCombatantFieldChangeHandler("token3Dflat", "onUpdate", onCTCameraTokenChanged);
	DB.addHandler("charsheet.*.token3Dflat", "onUpdate", onSourceCameraTokenChanged);
	DB.addHandler("npc.*.token3Dflat", "onUpdate", onSourceCameraTokenChanged);

	for _, nodeCT in pairs(CombatManager.getAllCombatantNodes()) do
		copyToCT(nodeCT);
	end
end

function addTokenFromCT(vImage, nodeCT, x, y)
	bAdding = true;
	copyToCT(nodeCT);
	local tokenMap = fAddTokenFromCT(vImage, nodeCT, x, y);
	bAdding = false;
	return tokenMap;
end

function getSourceNode(nodeCT)
	if not nodeCT then
		return nil;
	end

	local _, sRecord = DB.getValue(nodeCT, "link", "", "");
	if (sRecord or "") == "" then
		_, sRecord = DB.getValue(nodeCT, "sourcelink", "", "");
	end
	if (sRecord or "") == "" then
		return nil;
	end
	return DB.findNode(sRecord);
end

function copyToCT(nodeCT)
	if not nodeCT then
		return false;
	end

	local nodeSource = getSourceNode(nodeCT);
	if not nodeSource then
		return false;
	end

	local sNew = DB.getValue(nodeSource, "token3Dflat", "");
	local sOld = DB.getValue(nodeCT, "token3Dflat", "");
	if sNew == "" or sNew == sOld then
		return false;
	end

	DB.setValue(nodeCT, "token3Dflat", "token", sNew);
	return true;
end

function onSourceCameraTokenChanged(nodeField)
	local nodeSource = DB.getParent(nodeField);
	if not nodeSource then
		return;
	end

	local sPath = DB.getPath(nodeSource);
	for _, nodeCT in pairs(CombatManager.getAllCombatantNodes()) do
		local nodeLinked = getSourceNode(nodeCT);
		if nodeLinked and (DB.getPath(nodeLinked) == sPath) then
			copyToCT(nodeCT);
		end
	end
end

function onCTCameraTokenChanged(nodeField)
	local nodeCT = DB.getParent(nodeField);
	if not nodeCT then
		return;
	end

	local sPath = DB.getPath(nodeCT);
	local sNow = DB.getValue(nodeField, "");
	if bAdding or bRefresh then
		tApplied[sPath] = sNow;
		return;
	end
	if tApplied[sPath] == sNow then
		return;
	end
	tApplied[sPath] = sNow;
	if sNow == "" then
		return;
	end

	refreshMapToken(nodeCT);
end

function refreshMapToken(nodeCT)
	local tokenMap = CombatManager.getTokenFromCT(nodeCT);
	if not tokenMap or not tokenMap.getContainerNode then
		return;
	end
	local nodeContainer = tokenMap.getContainerNode();
	if not nodeContainer then
		return;
	end

	local x, y = tokenMap.getPosition();
	local nFacing = tokenMap.getOrientation and tokenMap.getOrientation() or 0;
	local nScale = nil;
	if tokenMap.getScale then
		nScale = tokenMap.getScale();
	end

	bRefresh = true;
	local newToken = CombatManager.addTokenFromCT(nodeContainer, nodeCT, x, y);
	if newToken then
		if newToken.setOrientation then
			newToken.setOrientation(nFacing);
		end
		if nScale and newToken.setScale then
			newToken.setScale(nScale);
		end
		tokenMap.delete();
		TokenManager.linkToken(nodeCT, newToken);
		TokenManager.updateVisibility(nodeCT);
		if TargetingManager and TargetingManager.updateTargetsFromCT then
			TargetingManager.updateTargetsFromCT(nodeCT, newToken);
		end
	end
	bRefresh = false;
end
