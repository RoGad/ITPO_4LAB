# Класс для описания ограничений аргумента
class ArgumentConstraints
  attr_reader :min, :max, :step, :name

  def initialize(min:, max:, step:, name:)
    @min = min.to_f
    @max = max.to_f
    @step = step.to_f
    @name = name
  end

  def to_hash
    {
      name: @name,
      min: @min,
      max: @max,
      step: @step
    }
  end
end


