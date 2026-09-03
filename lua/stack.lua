local stack = {};

-- ctor

function stack.new()
    local self  = {};
    self.m_back = 0;
    self.m_data = {};

    return self;
end

-- getters

function stack.size(self)
    return self.m_back;
end

function stack.data(self)
    return self.m_data;
end

function stack.back(self)
    return self.m_data[self.m_back];
end

function stack.front(self)
    return self.m_data[1];
end

function stack.empty(self)
    return self.m_back == 0;
end

-- setters

function stack.push_back(self, _v)
    self.m_back = self.m_back + 1;
    self.m_data[self.m_back] = _v;
end

function stack.pop_back(self)
    self.m_back = self.m_back - 1;
end

return stack;
