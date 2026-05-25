class BigDecimal
	def to_cd
		if self % 1 == 0
			return self.to_i
		else
			return self
		end
	end
end