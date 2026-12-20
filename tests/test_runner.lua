local TestRunner = {
    tests = {},
}

function TestRunner.test(name, testFunction)
    table.insert(TestRunner.tests, {
        name = name,
        testFunction = testFunction,
    })
end

function TestRunner.equal(expected, actual, message)
    if expected ~= actual then
        error(
            (message or "values are not equal")
                .. ": expected " .. tostring(expected)
                .. ", received " .. tostring(actual),
            2
        )
    end
end

function TestRunner.truthy(value, message)
    if not value then
        error(message or "expected a truthy value", 2)
    end
end

function TestRunner.doesNotError(callback, message)
    local succeeded, err = pcall(callback)
    if not succeeded then
        error((message or "unexpected error") .. ": " .. tostring(err), 2)
    end
end

function TestRunner.matches(pattern, value, message)
    if not tostring(value):match(pattern) then
        error(
            (message or "value does not match pattern")
                .. ": expected " .. pattern
                .. ", received " .. tostring(value),
            2
        )
    end
end

function TestRunner.run()
    local failures = 0

    for _, test in ipairs(TestRunner.tests) do
        local succeeded, err = pcall(test.testFunction)

        if succeeded then
            io.write("PASS " .. test.name .. "\n")
        else
            failures = failures + 1
            io.stderr:write("FAIL " .. test.name .. "\n" .. tostring(err) .. "\n")
        end
    end

    io.write(
        string.format(
            "\n%d tests, %d passed, %d failed\n",
            #TestRunner.tests,
            #TestRunner.tests - failures,
            failures
        )
    )

    if failures > 0 then
        os.exit(1)
    end
end

return TestRunner
