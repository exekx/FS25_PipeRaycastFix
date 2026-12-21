-- ============================================================================
-- PipeRaycastFix.lua
-- Adjusts pipe discharge raycast offset and direction on vehicle post-load
-- so spouts positioned below tall trailer rims still detect exactFillRootNode.
-- ============================================================================

PipeRaycastFix = {}
PipeRaycastFix.MIN_Y_OFFSET = 1.5

function PipeRaycastFix.applyToVehicle(vehicle)
    if vehicle == nil then
        return
    end

    local specPipe = vehicle.spec_pipe
    local specDischargeable = vehicle.spec_dischargeable
    if specPipe == nil or specDischargeable == nil then
        return
    end

    local nodeIndices = {}
    if type(specPipe.dischargeNodeIndex) == "number" then
        nodeIndices[specPipe.dischargeNodeIndex] = true
    end
    if type(specPipe.dischargeNodeMapping) == "table" then
        for _, mappedIndex in pairs(specPipe.dischargeNodeMapping) do
            if type(mappedIndex) == "number" then
                nodeIndices[mappedIndex] = true
            end
        end
    end

    for nodeIdx, _ in pairs(nodeIndices) do
        local dischargeNode = vehicle.getDischargeNodeByIndex ~= nil and vehicle:getDischargeNodeByIndex(nodeIdx)
            or (specDischargeable.dischargeNodes and specDischargeable.dischargeNodes[nodeIdx])

        if dischargeNode ~= nil and dischargeNode.raycast ~= nil and dischargeNode.raycast.node ~= nil then
            local changed = false
            local curOffset = dischargeNode.raycast.yOffset or 0
            if curOffset < PipeRaycastFix.MIN_Y_OFFSET then
                local delta = PipeRaycastFix.MIN_Y_OFFSET - curOffset
                dischargeNode.raycast.yOffset = PipeRaycastFix.MIN_Y_OFFSET
                dischargeNode.maxDistance = (dischargeNode.maxDistance or 10) + delta
                changed = true
            end

            if dischargeNode.raycast.useWorldNegYDirection ~= true then
                dischargeNode.raycast.useWorldNegYDirection = true
                changed = true
            end

            if changed then
                local vehName = (vehicle.getFullName ~= nil and vehicle:getFullName()) or vehicle.configFileName or "unknown"
                Logging.devInfo(
                    "[PipeRaycastFix] Adjusted pipe raycast for '%s' (node=%d, yOffset=%.2f, maxDist=%.2f)",
                    tostring(vehName), nodeIdx, dischargeNode.raycast.yOffset, dischargeNode.maxDistance
                )
            end
        end
    end
end

if Dischargeable ~= nil and Dischargeable.onPostLoad ~= nil then
    Dischargeable.onPostLoad = Utils.appendedFunction(Dischargeable.onPostLoad, PipeRaycastFix.applyToVehicle)
end
