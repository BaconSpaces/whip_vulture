-- server/admin.lua
-- Developer command: give yourself or another player a VULTURE.

Whip.command('givevulture', { dev = true, console = true }, function(source, args)
    local target = tonumber(args[1]) or source
    if not Whip.core:GetPlayer(target) then
        if source == 0 then
            print('Player ' .. target .. ' is not loaded.')
        else
            Whip.core:NotifyPlayer(source, 'Player not found.', 'error')
        end
        return
    end

    local ok, why = Whip.core:AddItem(target, 'whip_VULTURE', 1)
    if not ok then
        local msg = why or 'Could not add VULTURE.'
        if source == 0 then print(msg) else Whip.core:NotifyPlayer(source, msg, 'error') end
        return
    end

    Whip.core:NotifyPlayer(target, '🦅 VULTURE device added to your inventory.', 'success')
    if source ~= 0 and source ~= target then
        Whip.core:NotifyPlayer(source, 'VULTURE given to player ' .. target .. '.', 'info')
    end

    Whip.core:LogActivity(source, 'vulture_given', {
        detail = ('gave VULTURE to player %d'):format(target),
    })
end)

Whip.sayStarted()
