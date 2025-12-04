# Класс для хранения входных параметров вычисления
class CalculationInputs
  attr_accessor :a, :b, :c, :d, :f, :x

  def initialize(a:, b:, c:, d:, f:, x:)
    @a = a.to_f
    @b = b.to_f
    @c = c.to_f
    @d = d.to_f
    @f = f.to_f
    @x = x.to_f
  end

  def to_hash
    {
      a: @a,
      b: @b,
      c: @c,
      d: @d,
      f: @f,
      x: @x
    }
  end

  def to_s
    "a=#{@a}, b=#{@b}, c=#{@c}, d=#{@d}, f=#{@f}, x=#{@x}"
  end
end


